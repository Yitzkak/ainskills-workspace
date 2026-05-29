$Server = "premium339.web-hosting.com"
$User = "hello@scriptorfi.com"
$Pass = "4QCXV-Qule8"

try {
    $TcpClient = New-Object System.Net.Sockets.TcpClient($Server, 993)
    $SslStream = New-Object System.Net.Security.SslStream($TcpClient.GetStream(), $false)
    $SslStream.AuthenticateAsClient($Server, $null, [System.Net.SecurityProtocolType]::Tls12, $false)
    $Writer = New-Object System.IO.StreamWriter($SslStream)
    $Writer.NewLine = "`r`n"
    $Writer.AutoFlush = $true
    $Reader = New-Object System.IO.StreamReader($SslStream)
    $Reader.BaseStream.ReadTimeout = 10000

    # Read greeting
    $greeting = $Reader.ReadLine()
    Write-Output "GREETING: $greeting"

    # AUTH PLAIN: base64(\0user\0pass)
    $authStr = "`0$User`0$Pass"
    $authBytes = [System.Text.Encoding]::UTF8.GetBytes($authStr)
    $authB64 = [System.Convert]::ToBase64String($authBytes)
    Write-Output "AUTH B64: $authB64"
    
    $Writer.WriteLine("a001 AUTHENTICATE PLAIN $authB64")
    Start-Sleep -Milliseconds 2000

    $result = ""
    while ($true) {
        $line = $Reader.ReadLine()
        if ($null -eq $line) { break }
        $result += $line + "`n"
        if ($line.StartsWith("a001 ")) { break }
    }
    Write-Output "RESULT: $result"

    if ($result -match "a001 OK") {
        # Select INBOX
        $Writer.WriteLine("a002 SELECT INBOX")
        Start-Sleep -Milliseconds 1000
        $select = ""
        while ($true) {
            $line = $Reader.ReadLine()
            if ($null -eq $line) { break }
            $select += $line + "`n"
            if ($line.StartsWith("a002 ")) { break }
        }
        Write-Output "SELECT: $select"

        # Get unseen count
        $Writer.WriteLine("a003 STATUS INBOX (UNSEEN)")
        Start-Sleep -Milliseconds 1000
        $status = ""
        while ($true) {
            $line = $Reader.ReadLine()
            if ($null -eq $line) { break }
            $status += $line + "`n"
            if ($line.StartsWith("a003 ")) { break }
        }
        Write-Output "STATUS: $status"

        # Fetch recent (last 50)
        if ($select -match '\*\s(\d+)\sEXISTS') {
            $total = [int]$Matches[1]
            $start = [Math]::Max(1, $total - 49)
            $Writer.WriteLine("a004 FETCH $($start):$($total) (BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])")
            Start-Sleep -Milliseconds 3000
            $fetch = ""
            while ($true) {
                $line = $Reader.ReadLine()
                if ($null -eq $line) { break }
                $fetch += $line + "`n"
                if ($line.StartsWith("a004 ")) { break }
            }
            Write-Output "FETCH: $fetch"
        }
    }

    $Writer.WriteLine("a099 LOGOUT")
    Start-Sleep -Milliseconds 500
    $Writer.Close()
    $SslStream.Close()
    $TcpClient.Close()
}
catch {
    Write-Output "EXCEPTION: $($_.Exception.Message)"
}

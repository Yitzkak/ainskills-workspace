# Fast IMAP inbox check - just login, count, and check for recent human replies
$server = "premium339.web-hosting.com"
$username = "hello@scriptorfi.com"
$password = "4QCXV-Qule8;"

try {
    $tcp = New-Object System.Net.Sockets.TcpClient($server, 993)
    $tcp.ReceiveTimeout = 5000
    $tcp.SendTimeout = 5000
    $stream = $tcp.GetStream()
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.NewLine = "`r`n"
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($ssl)

    # Greeting
    Start-Sleep -Milliseconds 300
    while ($ssl.DataAvailable) { $reader.ReadLine() | Out-Null }

    # LOGIN
    $writer.WriteLine('a001 LOGIN "' + $username + '" "' + $password + '"')
    Start-Sleep -Milliseconds 800
    $loginResp = ""
    while ($ssl.DataAvailable) { $loginResp += $reader.ReadLine() + "`n" }
    
    if ($loginResp -match 'a001 OK') {
        Write-Output "LOGIN_OK"
        
        # SELECT INBOX
        $writer.WriteLine('a002 SELECT INBOX')
        Start-Sleep -Milliseconds 800
        $selectResp = ""
        while ($ssl.DataAvailable) { $selectResp += $reader.ReadLine() + "`n" }
        
        if ($selectResp -match '\* (\d+) EXISTS') {
            $total = [int]$Matches[1]
            Write-Output "EXISTS=$total"
        }
        if ($selectResp -match '\* (\d+) UNSEEN') {
            $unseen = [int]$Matches[1]
            Write-Output "UNSEEN=$unseen"
        } else {
            Write-Output "UNSEEN=0"
        }
        
        # SEARCH for recent unseen messages
        $writer.WriteLine('a003 SEARCH UNSEEN SINCE 25-May-2026')
        Start-Sleep -Milliseconds 1500
        $searchResp = ""
        while ($ssl.DataAvailable) { $searchResp += $reader.ReadLine() + "`n" }
        
        if ($searchResp -match 'a003 OK') {
            # Extract message IDs
            if ($searchResp -match '\* SEARCH (.+?)\r?\na003') {
                $ids = $Matches[1].Trim()
                Write-Output "UNSEEN_SINCE_25=$ids"
            } else {
                Write-Output "UNSEEN_SINCE_25="
            }
        }
        
        # Also check NEW keyword (RFC 3501)
        $writer.WriteLine('a004 SEARCH NEW')
        Start-Sleep -Milliseconds 1000
        $newResp = ""
        while ($ssl.DataAvailable) { $newResp += $reader.ReadLine() + "`n" }
        if ($newResp -match '\* SEARCH (.+?)\r?\na004') {
            Write-Output "NEW_IDS=$($Matches[1].Trim())"
        } else {
            Write-Output "NEW_IDS="
        }
        
        # Fetch headers of last 15 emails (most recent)
        if ($total -gt 0) {
            $start = [Math]::Max(1, $total - 14)
            $writer.WriteLine("a005 FETCH $($start):$($total) (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])")
            Start-Sleep -Milliseconds 2000
            $fetchResp = ""
            while ($ssl.DataAvailable -and $fetchResp.Length -lt 8000) {
                try {
                    $line = $reader.ReadLine()
                    if ($line -eq $null) { break }
                    $fetchResp += $line + "`n"
                    if ($line -match 'a005 OK|a005 BAD') { break }
                } catch { break }
            }
            Write-Output "FETCH_START"
            Write-Output $fetchResp
            Write-Output "FETCH_END"
        }
        
        $writer.WriteLine('a006 LOGOUT')
        Start-Sleep -Milliseconds 200
    } else {
        Write-Output "LOGIN_FAILED=$loginResp"
    }
    
    $ssl.Close(); $tcp.Close()
} catch {
    Write-Output "ERROR=$($_.Exception.Message)"
}

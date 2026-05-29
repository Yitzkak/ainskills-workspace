# Check Scriptorfi inbox via IMAP
$server = "premium339.web-hosting.com"
$port = 993
$username = "hello@scriptorfi.com"
$password = "4QCXV-Qule8"

try {
    $tcp = New-Object System.Net.Sockets.TcpClient($server, $port)
    $stream = $tcp.GetStream()
    
    # SSL
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($ssl)
    $reader.BaseStream.ReadTimeout = 10000
    
    # Read greeting
    Start-Sleep -Milliseconds 500
    $greeting = ""
    while ($ssl.DataAvailable) {
        $greeting += $reader.ReadLine() + "`n"
    }
    Write-Output "GREETING: OK"
    
    # Login
    $writer.WriteLine('a001 LOGIN "' + $username + '" "' + $password + '"')
    Start-Sleep -Milliseconds 500
    $loginResp = ""
    while ($ssl.DataAvailable) {
        $loginResp += $reader.ReadLine() + "`n"
    }
    Write-Output "LOGIN: $loginResp"
    
    if ($loginResp -match 'a001 OK') {
        # Select INBOX
        $writer.WriteLine('a002 SELECT INBOX')
        Start-Sleep -Milliseconds 500
        $selectResp = ""
        while ($ssl.DataAvailable) {
            $selectResp += $reader.ReadLine() + "`n"
        }
        Write-Output "SELECT: $selectResp"
        
        # Count messages - parse EXISTS
        if ($selectResp -match '\* (\d+) EXISTS') {
            $total = [int]$Matches[1]
            Write-Output "Total messages: $total"
            
            if ($total -gt 0) {
                # Get recent messages (last 50)
                $start = [Math]::Max(1, $total - 49)
                $writer.WriteLine("a003 FETCH $($start):$($total) (FLAGS BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])")
                Start-Sleep -Milliseconds 2000
                $fetchResp = ""
                while ($ssl.DataAvailable -or $true) {
                    $line = $reader.ReadLine()
                    if ($line -eq $null) { break }
                    $fetchResp += $line + "`n"
                    if ($line -match 'a003 OK') { break }
                    if ($line -match 'a003 BAD') { break }
                }
                Write-Output "FETCH RESULTS:"
                Write-Output $fetchResp
            }
        }
        
        $writer.WriteLine('a004 LOGOUT')
        Start-Sleep -Milliseconds 300
    }
    
    $ssl.Close()
    $tcp.Close()
    
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
}

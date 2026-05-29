$server = "premium339.web-hosting.com"
$user = "hello@scriptorfi.com"
$pass = "4QCXV-Qule8;"

try {
    $tcp = New-Object System.Net.Sockets.TcpList
    $tcp.Connect($server, 993)
    $tcp.ReceiveTimeout = 5000
    $tcp.SendTimeout = 5000
    $stream = $tcp.GetStream()
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.NewLine = "`r`n"
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($ssl)
    
    Start-Sleep -Milliseconds 200; $reader.ReadLine() | Out-Null
    
    $writer.WriteLine("a001 LOGIN `"$user`" `"$pass`"")
    $line = $reader.ReadLine()
    if ($line -match "a001 OK") {
        $writer.WriteLine("a002 SELECT INBOX")
        do { $line = $reader.ReadLine() } while ($line -notmatch 'a002 OK')
        
        # Get the last 30 messages headers to find the UMN one
        $writer.WriteLine("a003 FETCH 222:251 (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])")
        Write-Output "=== MSGS 222-251 ==="
        do {
            $line = $reader.ReadLine()
            if ($line -match '^(From:|Subject:|Date:|\* )') { Write-Output $line }
            if ($line -match 'a003 OK|a003 BAD') { break }
        } while ($true)
        
        $writer.WriteLine("a004 LOGOUT")
    }
    $ssl.Close(); $tcp.Close()
} catch { Write-Output "ERROR:$($_.Exception.Message)" }

$server = "premium339.web-hosting.com"
$user = "hello@scriptorfi.com"
$pass = "4QCXV-Qule8;"

try {
    $tcp = New-Object System.Net.Sockets.TcpClient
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
        
        # Fetch message 246 - the UMN Center for Writing
        $writer.WriteLine("a003 FETCH 246 BODY[]")
        Write-Output "=== MSG 246 FULL ==="
        do {
            $line = $reader.ReadLine()
            Write-Output $line
            if ($line -match 'a003 OK') { break }
            if ($line.Length -gt 5000) { Write-Output "[TRUNCATED...]"; break }
        } while ($true)
        
        $writer.WriteLine("a004 LOGOUT")
    }
    $ssl.Close(); $tcp.Close()
} catch { Write-Output "ERROR:$($_.Exception.Message)" }

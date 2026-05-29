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
        
        # Get messages 240-251 headers
        $writer.WriteLine("a003 FETCH 240:251 (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])")
        Write-Output "=== MSGS 240-251 HEADERS ==="
        do {
            $line = $reader.ReadLine()
            if ($line -match '^(From:|Subject:|Date:)') { Write-Output $line }
            if ($line -match 'a003 OK|a003 BAD') { break }
        } while ($true)
        
        # Also search for 'Center for Writing' in the Subject
        $writer.WriteLine("a004 SEARCH SUBJECT 'Center for Writing'")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH_CW:$line" } while ($line -notmatch 'a004 OK|a004 BAD')
        
        # Search for 'Transcription' in Subject
        $writer.WriteLine("a005 SEARCH SUBJECT 'Transcription'")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH_TR:$line" } while ($line -notmatch 'a005 OK|a005 BAD')
        
        $writer.WriteLine("a006 LOGOUT")
    }
    $ssl.Close(); $tcp.Close()
} catch { Write-Output "ERROR:$($_.Exception.Message)" }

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
        
        # Search for UMN email
        $writer.WriteLine("a003 SEARCH FROM writing.umn.edu")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH:$line" } while ($line -notmatch 'a003 OK|a003 BAD')
        
        # Also search for descript
        $writer.WriteLine("a004 SEARCH FROM descript.com")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH2:$line" } while ($line -notmatch 'a004 OK|a004 BAD')
        
        $writer.WriteLine("a005 LOGOUT")
    }
    $ssl.Close(); $tcp.Close()
} catch { Write-Output "ERROR:$($_.Exception.Message)" }

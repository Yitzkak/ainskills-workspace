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
        
        # Fetch UMN Center for Writing - try the exact From header match
        $writer.WriteLine("a003 SEARCH TEXT 'Center for Writing'")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH_UW:$line" } while ($line -notmatch 'a003 OK|a003 BAD')
        
        # Fetch Descript msg 242 - just the body
        $writer.WriteLine("a004 FETCH 242 (BODY.PEEK[TEXT])")
        $inBody = $false
        do {
            $line = $reader.ReadLine()
            if ($line -match 'Hi') { $inBody = $true }
            if ($inBody -and $line.Length -gt 0 -and $line -notmatch '^a004') { Write-Output $line }
            if ($line -match 'a004 OK') { break }
        } while ($true)
        
        # Also search for the writing@umn.edu
        $writer.WriteLine("a005 SEARCH TEXT 'umn.edu'")
        do { $line = $reader.ReadLine(); Write-Output "SEARCH_UMN:$line" } while ($line -notmatch 'a005 OK|a005 BAD')
        
        $writer.WriteLine("a006 LOGOUT")
    }
    $ssl.Close(); $tcp.Close()
} catch { Write-Output "ERROR:$($_.Exception.Message)" }

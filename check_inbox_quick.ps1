# Minimal IMAP inbox check with hard timeouts
$ErrorActionPreference = "Stop"
$server = "premium339.web-hosting.com"
$user = "hello@scriptorfi.com"
$pass = "4QCXV-Qule8;"

try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect($server, 993)
    $tcp.ReceiveTimeout = 4000
    $tcp.SendTimeout = 4000
    $stream = $tcp.GetStream()
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.NewLine = "`r`n"
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($ssl)
    
    # Skip greeting
    Start-Sleep -Milliseconds 200
    $greeting = $reader.ReadLine()
    
    # LOGIN (using AUTH LOGIN to avoid quoting issues)
    $writer.WriteLine("a001 LOGIN `"$user`" `"$pass`"")
    $line = $reader.ReadLine()
    if ($line -match "a001 OK") {
        Write-Output "LOGIN_OK"
        
        # SELECT
        $writer.WriteLine("a002 SELECT INBOX")
        $total = 0
        $unseen = 0
        do {
            $line = $reader.ReadLine()
            if ($line -match '\* (\d+) EXISTS') { $total = [int]$Matches[1]; Write-Output "TOTAL:$total" }
            if ($line -match '\* (\d+) UNSEEN') { $unseen = [int]$Matches[1]; Write-Output "UNSEEN:$unseen" }
        } while ($line -notmatch 'a002 OK|a002 BAD')
        
        # SEARCH UNSEEN recent
        $writer.WriteLine("a003 SEARCH UNSEEN SINCE 26-May-2026")
        $searchResult = ""
        do {
            $line = $reader.ReadLine()
            $searchResult += $line + "`n"
        } while ($line -notmatch 'a003 OK|a003 BAD')
        if ($searchResult -match '\* SEARCH (.+?)\r?\na003') {
            $ids = $Matches[1].Trim()
            Write-Output "NEW_IDS:$ids"
        }
        
        # Fetch headers of last 15 messages
        if ($total -gt 0) {
            $start = [Math]::Max(1, $total - 14)
            $writer.WriteLine("a004 FETCH $($start):$($total) (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])")
            Write-Output "=== LAST 15 HEADERS ==="
            do {
                $line = $reader.ReadLine()
                if ($line -match '^(From:|Subject:|Date:)') { Write-Output $line }
            } while ($line -notmatch 'a004 OK|a004 BAD')
        }
        
        $writer.WriteLine("a005 LOGOUT")
    } else {
        Write-Output "LOGIN_FAILED:$line"
    }
    
    $ssl.Close(); $tcp.Close()
} catch {
    Write-Output "ERROR:$($_.Exception.Message)"
}

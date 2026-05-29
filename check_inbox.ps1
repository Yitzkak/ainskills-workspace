param([switch]$Raw)

# Scriptorfi Inbox Check via IMAP using raw TCP/SSL
$Server = "premium339.web-hosting.com"
$Port = 993
$User = "hello@scriptorfi.com"
$Pass = "4QCXV-Qule8"

$ErrorActionPreference = "Stop"

try {
    # Connect
    $TcpClient = New-Object System.Net.Sockets.TcpClient($Server, $Port)
    $SslStream = New-Object System.Net.Security.SslStream($TcpClient.GetStream(), $false)
    $SslStream.AuthenticateAsClient($Server, $null, [System.Net.SecurityProtocolType]::Tls12, $false)

    $Writer = New-Object System.IO.StreamWriter($SslStream)
    $Writer.NewLine = "`r`n"
    $Writer.AutoFlush = $true
    $Reader = New-Object System.IO.StreamReader($SslStream)
    $Reader.BaseStream.ReadTimeout = 15000

    # Helper to read until tagged response
    function Read-IMAP {
        param([string]$Tag)
        $lines = @()
        $done = $false
        while (-not $done) {
            $line = $Reader.ReadLine()
            if ($null -eq $line) { $done = $true; break }
            $lines += $line
            if ($line.StartsWith("$Tag ")) { $done = $true }
        }
        return $lines -join "`n"
    }

    # Read greeting
    $greeting = $Reader.ReadLine()
    Write-Verbose "G: $greeting"

    # Login
    # Simple LOGIN with escaped quotes for special chars
    $Writer.WriteLine("A01 LOGIN {$($User.Length)}")
    $Writer.WriteLine($User)
    $Writer.WriteLine("{$($Pass.Length)}")
    $Writer.WriteLine($Pass)
    $loginResp = Read-IMAP 'A01'
    Write-Verbose "LOGIN: $loginResp"
    if ($loginResp -notmatch 'A01 OK') { throw "Login failed: $loginResp" }

    # Select INBOX
    $Writer.WriteLine('A02 SELECT INBOX')
    $selectResp = Read-IMAP 'A02'
    Write-Verbose "SELECT: $selectResp"

    # Parse EXISTS count
    $total = 0
    if ($selectResp -match '\*\s(\d+)\sEXISTS') {
        $total = [int]$Matches[1]
    }

    Write-Output "TOTAL:$total"
    Write-Verbose "Total messages: $total"

    if ($total -gt 0) {
        $start = [Math]::Max(1, $total - 49)

        # Fetch recent headers
        $Writer.WriteLine("A03 FETCH $($start):$($total) (FLAGS BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])")
        $fetchResp = Read-IMAP 'A03'

        # Extract messages
        $messages = @()
        $currentMsg = $null
        foreach ($mLine in ($fetchResp -split "`n")) {
            if ($mLine -match '^\* (\d+) FETCH') {
                if ($currentMsg) { $messages += $currentMsg }
                $currentMsg = @{Num = [int]$Matches[1]; Flags = @(); Subject = ''; From = ''; Date = ''}
                # Check for flags
                if ($mLine -match 'FLAGS \(([^)]*)\)') {
                    $currentMsg.Flags = $Matches[1] -split '\s+'
                }
            } elseif ($currentMsg) {
                if ($mLine -match '^Subject:\s*(.*)') { $currentMsg.Subject = $Matches[1].Trim() }
                elseif ($mLine -match '^From:\s*(.*)') { $currentMsg.From = $Matches[1].Trim() }
                elseif ($mLine -match '^Date:\s*(.*)') { $currentMsg.Date = $Matches[1].Trim() }
            }
        }
        if ($currentMsg) { $messages += $currentMsg }

        # Output as JSON-like
        foreach ($msg in $messages) {
            $isSeen = $msg.Flags -contains '\Seen' -or $msg.Flags -contains 'Seen'
            Write-Output ("MSG|" + $msg.Num + "|" + $isSeen + "|" + $msg.From + "|" + $msg.Subject + "|" + $msg.Date)
        }
    }

    # Logout
    $Writer.WriteLine('A04 LOGOUT')
    $logoutResp = Read-IMAP 'A04'
    Write-Verbose "LOGOUT: $logoutResp"

    $Reader.Close()
    $Writer.Close()
    $SslStream.Close()
    $TcpClient.Close()
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}

param(
    [string]$ToEmail,
    [string]$Subject,
    [string]$Body
)

$server = "premium339.web-hosting.com"
$port = 465
$user = "hello@scriptorfi.com"
$pass = "4QCXV-Qule8"

try {
    $client = New-Object System.Net.Sockets.TcpClient($server, $port)
    $stream = $client.GetStream()
    # Immediate SSL (SMTPS)
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.NewLine = "`r`n"
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($ssl)
    $reader.BaseStream.ReadTimeout = 15000

    function Read-Line {
        $line = $reader.ReadLine()
        return $line
    }

    function Read-Response {
        while ($true) {
            $line = $reader.ReadLine()
            if ($null -eq $line) { return "" }
            Write-Verbose "S: $line" -Verbose
            if ($line.Length -ge 4 -and $line[3] -eq ' ') { return $line }
        }
    }

    # Read greeting
    $greeting = Read-Line
    Write-Verbose "G: $greeting" -Verbose

    # EHLO
    $writer.WriteLine("EHLO scriptorfi.com")
    $ehlo = Read-Response
    Write-Verbose "EHLO: $ehlo" -Verbose

    # AUTH LOGIN
    $writer.WriteLine("AUTH LOGIN")
    $r1 = Read-Line
    Write-Verbose "AUTH: $r1" -Verbose

    $userB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($user))
    $writer.WriteLine($userB64)
    $r2 = Read-Line
    Write-Verbose "USER: $r2" -Verbose

    $passB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pass))
    $writer.WriteLine($passB64)
    $r3 = Read-Line
    Write-Verbose "PASS: $r3" -Verbose

    if ($r3 -notmatch "^235 ") {
        Write-Error "Auth failed: $r3"
        $ssl.Close()
        $client.Close()
        exit 1
    }

    # MAIL FROM
    $writer.WriteLine("MAIL FROM:<$user>")
    $mf = Read-Line
    Write-Verbose "MAIL FROM: $mf" -Verbose

    # RCPT TO
    $writer.WriteLine("RCPT TO:<$ToEmail>")
    $rcpt = Read-Line
    Write-Verbose "RCPT TO: $rcpt" -Verbose

    if ($rcpt -notmatch "^250 ") {
        Write-Error "RCPT failed: $rcpt"
        $writer.WriteLine("QUIT")
        $ssl.Close()
        $client.Close()
        exit 1
    }

    # DATA
    $writer.WriteLine("DATA")
    $dataStart = Read-Line
    Write-Verbose "DATA: $dataStart" -Verbose

    # Send message
    $writer.WriteLine("From: Scriptorfi <$user>")
    $writer.WriteLine("To: $ToEmail")
    $writer.WriteLine("Subject: $Subject")
    $writer.WriteLine("MIME-Version: 1.0")
    $writer.WriteLine("Content-Type: text/plain; charset=utf-8")
    $writer.WriteLine("")
    $writer.WriteLine($Body)
    $writer.WriteLine(".")
    $sendResult = Read-Line
    Write-Verbose "SEND: $sendResult" -Verbose

    $writer.WriteLine("QUIT")
    $ssl.Close()
    $client.Close()

    if ($sendResult -match "^250 ") {
        Write-Output "OK|Sent to $ToEmail"
        return $true
    } else {
        Write-Output "FAIL|$sendResult"
        return $false
    }

} catch {
    Write-Output "ERROR|$($_.Exception.Message)"
    exit 1
}

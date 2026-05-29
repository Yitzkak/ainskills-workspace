$server = "premium339.web-hosting.com"
$port = 587
$user = "hello@scriptorfi.com"
$pass = "4QCXV-Qule8"
$to = "hello@scriptorfi.com"
$subject = "Test SMTP raw"
$body = "Testing raw SMTP."

try {
    Write-Output "Connecting to $server`:$port ..."
    $client = New-Object System.Net.Sockets.TcpClient($server, $port)
    $stream = $client.GetStream()
    $writer = New-Object System.IO.StreamWriter($stream)
    $writer.NewLine = "`r`n"
    $writer.AutoFlush = $true
    $reader = New-Object System.IO.StreamReader($stream)
    $reader.BaseStream.ReadTimeout = 10000

    function Read-SMTP {
        $lines = @()
        while ($true) {
            $line = $reader.ReadLine()
            if ($null -eq $line) { break }
            Write-Output "S: $line"
            $lines += $line
            if ($line.Length -ge 4 -and $line[3] -eq ' ') { break }
        }
        return $lines
    }

    # Read greeting
    Write-Output "--- Greeting ---"
    Read-SMTP

    # EHLO
    Write-Output "--- EHLO ---"
    $writer.WriteLine("EHLO scriptorfi.com")
    Read-SMTP

    # STARTTLS
    Write-Output "--- STARTTLS ---"
    $writer.WriteLine("STARTTLS")
    Read-SMTP

    Write-Output "--- Upgrading to SSL ---"
    $ssl = New-Object System.Net.Security.SslStream($stream, $false)
    $ssl.AuthenticateAsClient($server)
    $writer2 = New-Object System.IO.StreamWriter($ssl)
    $writer2.NewLine = "`r`n"
    $writer2.AutoFlush = $true
    $reader2 = New-Object System.IO.StreamReader($ssl)

    # Re-EHLO after STARTTLS
    Write-Output "--- EHLO2 ---"
    $writer2.WriteLine("EHLO scriptorfi.com")
    $reader2.ReadLine()  # greeting
    # Read until complete
    while ($true) {
        $line = $reader2.ReadLine()
        if ($null -eq $line) { break }
        Write-Output "S: $line"
        if ($line.Length -ge 4 -and $line[3] -eq ' ') { break }
    }

    # AUTH LOGIN
    Write-Output "--- AUTH LOGIN ---"
    $writer2.WriteLine("AUTH LOGIN")
    $r = $reader2.ReadLine()
    Write-Output "S: $r"

    # User b64
    $userB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($user))
    $writer2.WriteLine($userB64)
    $r = $reader2.ReadLine()
    Write-Output "S: $r"

    # Pass b64
    $passB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pass))
    $writer2.WriteLine($passB64)
    $r = $reader2.ReadLine()
    Write-Output "S: $r"

    if ($r -match "^235 ") {
        # Send mail
        $writer2.WriteLine("MAIL FROM:<$user>")
        Write-Output "C: MAIL FROM:<$user>"
        $r = $reader2.ReadLine()
        Write-Output "S: $r"

        $writer2.WriteLine("RCPT TO:<$to>")
        Write-Output "C: RCPT TO:<$to>"
        $r = $reader2.ReadLine()
        Write-Output "S: $r"

        $writer2.WriteLine("DATA")
        Write-Output "C: DATA"
        $r = $reader2.ReadLine()
        Write-Output "S: $r"

        $writer2.WriteLine("Subject: $subject")
        $writer2.WriteLine("From: Scriptorfi <$user>")
        $writer2.WriteLine("To: $to")
        $writer2.WriteLine("")
        $writer2.WriteLine($body)
        $writer2.WriteLine(".")
        $r = $reader2.ReadLine()
        Write-Output "S: $r"

        $writer2.WriteLine("QUIT")
        Write-Output "C: QUIT"
        $r = $reader2.ReadLine()
        Write-Output "S: $r"
    }

    $ssl.Close()
    $client.Close()
    Write-Output "DONE"
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    Write-Output "STACK: $($_.ScriptStackTrace)"
}

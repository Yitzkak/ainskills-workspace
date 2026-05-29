$Server = "premium339.web-hosting.com"
$User = "hello@scriptorfi.com"
$Pass = "4QCXV-Qule8"

try {
    $TcpClient = New-Object System.Net.Sockets.TcpClient($Server, 993)
    $SslStream = New-Object System.Net.Security.SslStream($TcpClient.GetStream(), $false)
    $SslStream.AuthenticateAsClient($Server, $null, [System.Net.SecurityProtocolType]::Tls12, $false)
    $Writer = New-Object System.IO.StreamWriter($SslStream)
    $Writer.NewLine = "`r`n"
    $Writer.AutoFlush = $true
    $Reader = New-Object System.IO.StreamReader($SslStream)
    $Reader.BaseStream.ReadTimeout = 10000

    # Read greeting
    $greeting = $Reader.ReadLine()
    Write-Output "GREETING: $greeting"

    # LOGIN
    $cmd = "a001 LOGIN $User $Pass"
    Write-Output "CMD: a001 LOGIN hello@scriptorfi.com 4QCXV-****"
    $Writer.WriteLine($cmd)
    Start-Sleep -Milliseconds 2000

    $result = ""
    while ($true) {
        $line = $Reader.ReadLine()
        if ($null -eq $line) { break }
        $result += $line + "`n"
        if ($line.StartsWith("a001 ")) { break }
    }
    Write-Output "RESULT: $result"

    $Writer.Close()
    $SslStream.Close()
    $TcpClient.Close()
}
catch {
    Write-Output "EXCEPTION: $($_.Exception.Message)"
}

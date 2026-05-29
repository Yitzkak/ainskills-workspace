$server = "premium339.web-hosting.com"
$ports = @(25, 465, 587, 2525, 993, 143)
foreach ($port in $ports) {
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $async = $tcp.BeginConnect($server, $port, $null, $null)
        $wait = $async.AsyncWaitHandle.WaitOne(5000)
        if ($wait -and $tcp.Connected) {
            Write-Output "PORT $port - OPEN"
            $tcp.Close()
        } else {
            Write-Output "PORT $port - closed/timeout"
            $tcp.Close()
        }
    } catch {
        Write-Output "PORT $port - error: $($_.Exception.Message)"
    }
}

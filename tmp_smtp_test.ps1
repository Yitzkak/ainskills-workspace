try {
  $tcp = New-Object System.Net.Sockets.TcpClient
  $result = $tcp.BeginConnect('184.94.213.241',587,$null,$null)
  $wait = $result.AsyncWaitHandle.WaitOne(5000,$false)
  if ($wait -and $tcp.Connected) {
    Write-Host 'CONNECTED'
  } else {
    Write-Host 'TIMEOUT'
  }
  $tcp.Close()
} catch {
  Write-Host ('ERROR: ' + $_.Exception.Message)
}

try {
    Write-Output "Testing SMTP connection..."
    $smtp = New-Object Net.Mail.SmtpClient("premium339.web-hosting.com", 587)
    $smtp.EnableSsl = $false
    $smtp.Credentials = New-Object System.Net.NetworkCredential("hello@scriptorfi.com", "4QCXV-Qule8")
    $msg = New-Object Net.Mail.MailMessage
    $msg.From = New-Object Net.Mail.MailAddress("hello@scriptorfi.com", "Scriptorfi")
    $msg.To.Add("hello@scriptorfi.com")
    $msg.Subject = "SMTP Test no-SSL"
    $msg.Body = "Testing SMTP."
    Write-Output "Sending..."
    $smtp.Send($msg)
    Write-Output "OK! Sent."
} catch {
    Write-Output "ERROR: $($_.Exception.Message)"
    Write-Output "INNER: $($_.Exception.InnerException.Message)"
}

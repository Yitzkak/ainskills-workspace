# SMTP Test
$ErrorActionPreference = "Stop"
try {
    $smtp = New-Object Net.Mail.SmtpClient("premium339.web-hosting.com", 587)
    $smtp.EnableSsl = $true
    $smtp.Credentials = New-Object System.Net.NetworkCredential("hello@scriptorfi.com", "4QCXV-Qule8")
    $msg = New-Object Net.Mail.MailMessage("hello@scriptorfi.com", "hello@scriptorfi.com")
    $msg.Subject = "SMTP Test " + (Get-Date -Format "yyyy-MM-dd HH:mm")
    $msg.Body = "This is a test to verify SMTP is working."
    $msg.From = "hello@scriptorfi.com"
    Write-Output "Sending test email..."
    $smtp.Send($msg)
    Write-Output "SMTP OK - Email sent successfully"
} catch {
    Write-Output "SMTP ERROR: $($_.Exception.Message)"
}

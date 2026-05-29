# Scriptorfi Outreach - Day 17 Batch 2 (May 17, 2026)

$SmtpServer = "premium339.web-hosting.com"
$Port = 587
$From = "hello@scriptorfi.com"
$Password = "4QCXV-Qule8;"

$leads = @(
    @{ name = "Rich Brooks - Agents of Change"; email = "rich@theagentsofchange.com"; show = "The Agents of Change Digital Marketing Podcast"; note = "Marketing interviews" }
    @{ name = "Content Allies - Jake & TJ"; email = "hello@contentallies.com"; show = "Leaders of B2B Podcast"; note = "B2B podcast production agency" }
    @{ name = "Omer Khan - SaaS Podcast"; email = "omer@saasclub.io"; show = "The SaaS Podcast"; note = "SaaS founders" }
    @{ name = "Tan Sukhera - Piar Podcast"; email = "tan@piar.co"; show = "The Piar Podcast"; note = "PR & Comms interviews" }
)

$results = @()
$sent = 0
$failed = 0

Write-Host "=== SCRIPTORFI OUTREACH - Day 17 Batch 2 ==="
Write-Host "Leads: $($leads.Count)`n"

foreach ($lead in $leads) {
    $subject = "Transcribe your podcast interviews in 12 hours"

    $body = @"
Hey $($lead.name),

Quick one — I run Scriptorfi, a human-reviewed transcription service at $0.50/min with 12-hour turnaround.

Your $($lead.show) features $($lead.note) with tons of valuable content that should be searchable, quotable, and repurposable. Transcripts open up blog posts, show notes, SEO, and social clips from every episode.

First 10 minutes free if you want to test the quality.

Reply if interested.

Best,
Scriptorfi
hello@scriptorfi.com
"@

    Write-Host "Sending to $($lead.name) ($($lead.email))..." -NoNewline

    try {
        $smtp = New-Object Net.Mail.SmtpClient($SmtpServer, $Port)
        $smtp.EnableSsl = $true
        $smtp.Credentials = New-Object Net.NetworkCredential($From, $Password)
        $smtp.Timeout = 15000

        $msg = New-Object Net.Mail.MailMessage
        $msg.From = $From
        $msg.To.Add($lead.email)
        $msg.Subject = $subject
        $msg.Body = $body

        $smtp.Send($msg)
        $msg.Dispose()
        $smtp.Dispose()

        Write-Host " OK" -ForegroundColor Green
        $sent++

        $results += [PSCustomObject]@{
            name = $lead.name
            email = $lead.email
            success = $true
            error = $null
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
        }
    } catch {
        Write-Host " FAIL: $($_.Exception.Message)" -ForegroundColor Red
        $failed++

        $results += [PSCustomObject]@{
            name = $lead.name
            email = $lead.email
            success = $false
            error = $_.Exception.Message
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")
        }
    }

    if ($leads.IndexOf($lead) -lt $leads.Count - 1) {
        Start-Sleep -Seconds 3
    }
}

Write-Host "`n=== BATCH 2 RESULTS: $sent sent, $failed failed ===" `
    -ForegroundColor $(if ($failed -eq 0) {"Green"} else {"Yellow"})

# Update tracking.json
$trackingFile = "C:\Users\bevin\OneDrive\Desktop\Scriptorfi\social-scheduler\data\tracking.json"
if (Test-Path $trackingFile) {
    $tracking = Get-Content $trackingFile -Raw | ConvertFrom-Json
    $newEntries = $results | Where-Object { $_.success } | ForEach-Object {
        [PSCustomObject]@{
            name = $_.name
            date = "2026-05-17"
            status = "sent"
            campaign = "podcaster"
        }
    }
    $tracking.outreach += $newEntries
    $tracking | ConvertTo-Json -Depth 10 | Set-Content $trackingFile -Force
    Write-Host "Updated tracking.json with $($newEntries.Count) new entries"
}

$results | ConvertTo-Json -Depth 5 | Set-Content "C:\Users\bevin\.openclaw\workspace\outreach-results-day17-batch2.json" -Force
Write-Host "Results saved"

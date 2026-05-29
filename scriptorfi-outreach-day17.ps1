# Scriptorfi Outreach - Day 17 (May 17, 2026)
# Sends outreach emails to new podcast leads found today

$SmtpServer = "premium339.web-hosting.com"
$Port = 587
$From = "hello@scriptorfi.com"
$Password = "4QCXV-Qule8;"

$leads = @(
    @{ name = "Foundersuite (How I Raised It)"; email = "hello@foundersuite.com"; show = "How I Raised It"; tag = "founder-podcast" }
    @{ name = "Solfate Podcast"; email = "podcast@solfate.com"; show = "Solfate Podcast"; tag = "founder-podcast" }
    @{ name = "Food Founders (Froghop)"; email = "froghop@whydigitalmktg.co.uk"; show = "Food Founders Interviews"; tag = "founder-podcast" }
    @{ name = "The BOOST Podcast"; email = "elena@mosaicgrowthpartners.com"; show = "The BOOST Podcast"; tag = "founder-podcast" }
    @{ name = "Nick Frost (Solfate)"; email = "nick@solfate.com"; show = "Solfate Podcast"; tag = "founder-podcast" }
    @{ name = "James (Solfate)"; email = "james@solfate.com"; show = "Solfate Podcast"; tag = "founder-podcast" }
    @{ name = "Transcripted.ai"; email = "hello@transcripted.ai"; show = "AI Podcast Summaries"; tag = "ai-tools" }
    @{ name = "WP-Tonic"; email = "info@wp-tonic.com"; show = "WP-Tonic Podcast"; tag = "saas-podcast" }
)

$trackingFile = "C:\Users\bevin\OneDrive\Desktop\Scriptorfi\social-scheduler\data\tracking.json"

# Read current tracking
$tracking = $null
if (Test-Path $trackingFile) {
    $tracking = Get-Content $trackingFile -Raw | ConvertFrom-Json
}

$results = @()
$sent = 0
$failed = 0

Write-Host "=== SCRIPTORFI OUTREACH - May 17, 2026 ==="
Write-Host "Server: $SmtpServer`:$Port"
Write-Host "From: $From"
Write-Host "Leads: $($leads.Count)`n"

foreach ($lead in $leads) {
    $subject = "Transcribe your podcast interviews in 12 hours"
    
    $body = @"
Hey $($lead.name),

Quick one — I run Scriptorfi, a human-reviewed transcription service at $0.50/min with 12-hour turnaround.

Your $($lead.show) interviews are packed with content that should be searchable, quotable, and repurposable. Transcripts = blog posts, show notes, SEO, and social clips from every episode.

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
    
    # 3s delay between sends
    if ($leads.IndexOf($lead) -lt $leads.Count - 1) {
        Start-Sleep -Seconds 3
    }
}

Write-Host "`n=== RESULTS: $sent sent, $failed failed ===" -ForegroundColor $(if ($failed -eq 0) {"Green"} else {"Yellow"})

# Update tracking.json
if ($tracking) {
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

# Save detailed results
$resultsPath = "C:\Users\bevin\.openclaw\workspace\outreach-results-day17.json"
$results | ConvertTo-Json -Depth 5 | Set-Content $resultsPath -Force
Write-Host "Detailed results saved to $resultsPath"

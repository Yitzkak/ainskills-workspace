param()

$ErrorActionPreference = "Stop"

Write-Host "=== SCRIPTORFI DAY 12 OUTREACH ==="
Write-Host "Date: 2026-05-16"
Write-Host ""

# SMTP config
$smtpServer = "premium339.web-hosting.com"
$smtpPort = 587
$username = "hello@scriptorfi.com"
$password = "4QCXV-Qule8;"

# Test SMTP connection first
Write-Host "Testing SMTP connection to $smtpServer`:$smtpPort ..."
try {
  $tcp = New-Object System.Net.Sockets.TcpClient
  $async = $tcp.BeginConnect('184.94.213.241',$smtpPort,$null,$null)
  $waited = $async.AsyncWaitHandle.WaitOne(10000,$false)
  if (-not ($waited -and $tcp.Connected)) {
    Write-Host "SMTP CONNECTION FAILED (timeout)"
    exit 1
  }
  $tcp.Close()
  Write-Host "SMTP connection OK"
} catch {
  Write-Host "SMTP CONNECTION FAILED: $($_.Exception.Message)"
  exit 1
}

# Create SMTP client
$smtp = New-Object Net.Mail.SmtpClient($smtpServer, $smtpPort)
$smtp.EnableSsl = $true
$smtp.Credentials = New-Object Net.NetworkCredential($username, $password)

function Send-Pitch($Name, $Email, $Subject, $Body) {
  $msg = New-Object Net.Mail.MailMessage
  $msg.From = $username
  $msg.To.Add($Email)
  $msg.Subject = $Subject
  $msg.Body = $Body
  try {
    $smtp.Send($msg)
    return $true
  } catch {
    Write-Host "FAIL: $Name - $($_.Exception.Message)"
    return $false
  }
}

$results = @()
$totalSent = 0
$totalFailed = 0

# ========== NICHE 1: YouTube podcasters / video podcasters ==========
Write-Host "`n=== VIDEO PODCASTERS (YouTube + Podcast) ==="
$video = @(
  @{Name="H3 Podcast"; Email="ethan@h3h3productions.com"}, 
  @{Name="Impaulsive"; Email="impaulsive@mike.in"},
  @{Name="Theo Von"; Email="theo@theovon.com"},
  @{Name="Andrew Schulz (Flagrant)"; Email="andrew@newnation.co"},
  @{Name="Tim Dillon"; Email="tim@timdillon.com"}
)

foreach ($p in $video) {
  Write-Host "  -> $($p.Name) ($($p.Email))"
  $ok = Send-Pitch -Name $p.Name -Email $p.Email -Subject "YouTube transcripts for your podcast clips" -Body @"
Hi $($p.Name),

Quick pitch — I run Scriptorfi (human-reviewed transcription at $0.50/min, 12-hour turnaround).

Your podcast generates hours of video content every week. Most of that audio-video gold sits untranscribed. With clean transcripts you get:
- Auto-generated YouTube captions (better SEO)
- Blog posts from every episode
- Social clips with pull quotes
- Show notes written for you

First 10 minutes free so you can see the quality difference vs. AI-only transcripts.

Reply if interested.

Best,
Scriptorfi
hello@scriptorfi.com
"@
  if ($ok) { $totalSent++; $results += @{name=$p.Name; email=$p.Email; status="sent"; date="2026-05-16"; campaign="video-podcaster"} }
  else { $totalFailed++ }
  Start-Sleep -Seconds 3
}

# ========== NICHE 2: Christian ministry leaders (new ones, not in tracking) ==========
Write-Host "`n=== NEW CHRISTIAN MINISTRIES ==="
$ministry = @(
  @{Name="Ligonier Ministries"; Email="info@ligonier.org"},
  @{Name="John Piper (Desiring God)"; Email="info@desiringgod.org"},
  @{Name="The Gospel Coalition"; Email="info@thegospelcoalition.org"},
  @{Name="Christianity Today"; Email="podcasts@christianitytoday.com"},
  @{Name="Bethlehem College & Seminary"; Email="info@bcsmn.edu"}
)

foreach ($m in $ministry) {
  Write-Host "  -> $($m.Name) ($($m.Email))"
  $ok = Send-Pitch -Name $m.Name -Email $m.Email -Subject "Transcription for your teaching content" -Body @"
Hi $($m.Name) team,

I run Scriptorfi — human-reviewed transcription at $0.50/min, 12-hour turnaround.

Your sermons, teachings, and podcasts are rich with content that deserves to be searchable and shareable in text form. Transcripts open up your content for:
- Searchable sermon archives
- Blog posts from teachings
- Social media clip text
- Accessibility for hearing-impaired audiences

Happy to do a free 10-minute sample so you can see the quality.

Best,
Scriptorfi
hello@scriptorfi.com
"@
  if ($ok) { $totalSent++; $results += @{name=$m.Name; email=$m.Email; status="sent"; date="2026-05-16"; campaign="ministry"} }
  else { $totalFailed++ }
  Start-Sleep -Seconds 3
}

# ========== NICHE 3: Short-form / social podcasters (new niche) ==========
Write-Host "`n=== SHORT-FORM / SOCIAL PODCASTERS ==="
$social = @(
  @{Name="The H3TV Clips"; Email="clips@h3h3productions.com"},
  @{Name="The Why Files"; Email="hello@thewhyfiles.com"},
  @{Name="Nick DiGiovanni"; Email="hello@nickdigiovanni.com"},
  @{Name="Matt Wood"; Email="matt@twoshow.com"}
)

foreach ($s in $social) {
  Write-Host "  -> $($s.Name) ($($s.Email))"
  $ok = Send-Pitch -Name $s.Name -Email $s.Email -Subject "Quick question about your content workflow" -Body @"
Hi $($s.Name) team,

I run Scriptorfi — human-reviewed transcription at $0.50/min, 12-hour turnaround.

Your content is high-frequency and high-energy. Transcripts help with:
- YouTube description text and chapters
- Auto-captions for any platform
- Quote cards for social clips
- Repurposing content to text-based platforms

First 10 minutes free if you want to test the quality.

Best,
Scriptorfi
hello@scriptorfi.com
"@
  if ($ok) { $totalSent++; $results += @{name=$s.Name; email=$s.Email; status="sent"; date="2026-05-16"; campaign="social-podcaster"} }
  else { $totalFailed++ }
  Start-Sleep -Seconds 3
}

Write-Host "`n========================================="
Write-Host "TOTAL SENT: $totalSent"
Write-Host "TOTAL FAILED: $totalFailed"
Write-Host "========================================="

# Save results
$results | ConvertTo-Json | Out-File -FilePath "C:\Users\bevin\.openclaw\workspace\day12_results.json" -Encoding utf8
Write-Host "Results saved to day12_results.json"

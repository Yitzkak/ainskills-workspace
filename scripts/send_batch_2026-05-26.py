import csv
import smtplib
import ssl
import sys
import time
import json
from pathlib import Path
from email.message import EmailMessage

CSV_PATH = Path('leadlists/outreach_batch_2026-05-26.csv')
RESULTS_PATH = Path('outreach-results-day26.json')

# Load email config
with open('state/email_runtime.json') as f:
    cfg = json.load(f)

body_template = """Hi there,

Quick question - are you still transcribing your podcast interviews by hand?

I built Scriptorfi (scriptorfi.com) for exactly this. Human-reviewed transcription at $0.50/min, 12-hour turnaround, accurate speaker labels.

Happy to transcribe a sample episode for free so you can see the quality.

Worth a try?

Best,
Yitzkak
hello@scriptorfi.com
"""

legal_body_template = """Hi team,

Quick question - are your deposition and legal proceedings still transcribed manually?

I built Scriptorfi (scriptorfi.com) for professional audio transcription. Human-reviewed, $0.50/min, 12-hour turnaround. Every word matters in legal transcripts.

Happy to do a sample for free so you can check the accuracy.

Best,
Yitzkak
hello@scriptorfi.com
"""

research_body_template = """Hi there,

Quick question - are your research interview transcripts still done by hand or using automated tools?

I built Scriptorfi (scriptorfi.com) specifically for research audio. Human-reviewed transcription at $0.50/min, 12-hour turnaround, formatted for NVivo/Dedoose.

Happy to transcribe a sample interview for free so you can see the quality.

Best,
Yitzkak
hello@scriptorfi.com
"""

ctx = ssl.create_default_context()

with CSV_PATH.open(newline='', encoding='utf-8') as f:
    rows = list(csv.DictReader(f))

print(f"Total targets: {len(rows)}")
success = 0
failed = 0
results = []

for i, row in enumerate(rows):
    to = row['to'].strip()
    lead = row['lead'].strip()
    campaign = row.get('campaign', 'general').strip()
    
    if campaign == 'legal':
        body = legal_body_template
    elif campaign == 'research':
        body = research_body_template
    else:
        body = body_template
    
    subject = row['subject'].strip()
    
    msg = EmailMessage()
    msg['From'] = 'Yitzkak <hello@scriptorfi.com>'
    msg['To'] = to
    msg['Subject'] = subject
    msg.set_content(body)
    
    try:
        with smtplib.SMTP_SSL(cfg['smtp_host'], int(cfg['smtp_port']), context=ctx, timeout=30) as s:
            s.login(cfg['email'], cfg['password'])
            s.sendmail(cfg['email'], [to], msg.as_bytes())
        print(f"[{i+1}/{len(rows)}] SENT | {lead} | {to}")
        results.append({"name": lead, "email": to, "success": True, "error": None})
        success += 1
        time.sleep(1.5)
    except Exception as e:
        print(f"[{i+1}/{len(rows)}] FAIL | {lead} | {to} | {e}")
        results.append({"name": lead, "email": to, "success": False, "error": str(e)})
        failed += 1

with RESULTS_PATH.open('w', encoding='utf-8') as f:
    json.dump(results, f, indent=2)

print(f"\nDone. {success} sent, {failed} failed")
print(f"Results saved to {RESULTS_PATH}")

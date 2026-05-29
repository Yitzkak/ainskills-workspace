import csv
import smtplib
import ssl
import sys
import time
from pathlib import Path
from email.message import EmailMessage

CSV_PATH = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('leadlists/may4_targets.csv')

body_template = """Hi there,

Quick question - are your PhD students still transcribing research interviews by hand?

I built Scriptorfi (scriptorfi.com) for exactly this. $0.50/min, human-reviewed, 12-hour turnaround.

If anyone in your department is drowning in interview audio, I'm happy to transcribe a sample file for free so they can see the quality.

Worth a try?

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

for i, row in enumerate(rows):
    to = row['to'].strip()
    lead = row['lead'].strip()
    subject = row['subject'].strip()
    
    msg = EmailMessage()
    msg['From'] = 'Yitzkak <hello@scriptorfi.com>'
    msg['To'] = to
    msg['Subject'] = subject
    msg.set_content(body_template)
    
    try:
        with smtplib.SMTP_SSL('premium339.web-hosting.com', 465, context=ctx, timeout=30) as s:
            s.login('hello@scriptorfi.com', '4QCXV-Qule8;')
            s.sendmail('hello@scriptorfi.com', [to], msg.as_bytes())
        print(f"[{i+1}/{len(rows)}] SENT | {lead} | {to}")
        success += 1
        time.sleep(1)
    except Exception as e:
        print(f"[{i+1}/{len(rows)}] FAIL | {lead} | {to} | {e}")
        failed += 1

print(f"\nDone. {success} sent, {failed} failed")

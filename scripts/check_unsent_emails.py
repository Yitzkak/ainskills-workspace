import csv

# Read sent emails
sent_emails = set()
with open('leadlists/additional_outreach_batch_2026-04-16.csv', 'r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        sent_emails.add(row['to'].lower())

# Read shortlist
unsent = []
with open('leadlists/verified_email_shortlist_2026-04-16.csv', 'r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        email = row['email'].lower()
        if email not in sent_emails:
            unsent.append((row['lead'], email, row.get('niche', ''), row.get('website', '')))

print(f"Found {len(unsent)} unsent emails from shortlist:")
for lead, email, niche, website in unsent:
    print(f"{lead},{email},{niche},{website}")
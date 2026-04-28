import csv

# Read sent emails
sent_emails = set()
with open('leadlists/additional_outreach_batch_2026-04-16.csv', 'r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        sent_emails.add(row['to'].lower())

# Read shortlist - handle quoted fields with commas
unsent = []
with open('leadlists/verified_email_shortlist_2026-04-16.csv', 'r', encoding='utf-8') as f:
    # Use csv.reader to handle quoted fields properly
    reader = csv.reader(f)
    headers = next(reader)  # Get headers
    for row in reader:
        # Reconstruct as dict
        row_dict = dict(zip(headers, row))
        email = row_dict['email'].lower()
        if email not in sent_emails:
            unsent.append((row_dict['lead'], email, row_dict.get('niche', ''), row_dict.get('website', '')))

print(f"Found {len(unsent)} unsent emails from shortlist:")
for lead, email, niche, website in unsent:
    print(f"{lead},{email},{niche},{website}")
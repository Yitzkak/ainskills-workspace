import csv

# Read sent emails
sent_emails = set()
with open('leadlists/additional_outreach_batch_2026-04-16.csv', 'r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        sent_emails.add(row['to'].lower())

print('Unsent emails from shortlist:')
count = 0
unsent_list = []

with open('leadlists/verified_email_shortlist_2026-04-16.csv', 'r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        email = row['email'].lower()
        if email not in sent_emails:
            count += 1
            unsent_list.append(row)
            print(f"{row['lead']}: {email}")

print(f'\nTotal unsent: {count}')

# Create a new CSV with unsent emails
if unsent_list:
    with open('leadlists/unsent_from_shortlist_2026-04-17.csv', 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=reader.fieldnames)
        writer.writeheader()
        writer.writerows(unsent_list)
    print(f'\nSaved to leadlists/unsent_from_shortlist_2026-04-17.csv')
import argparse
import csv
import subprocess
import sys
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description='Send outreach emails from a CSV via send_with_sent_copy.py')
    parser.add_argument('csv_path')
    args = parser.parse_args()

    csv_path = Path(args.csv_path)
    sender = Path(__file__).with_name('send_with_sent_copy.py')

    with csv_path.open(newline='', encoding='utf-8') as f:
        rows = list(csv.DictReader(f))

    for row in rows:
        lead = row['lead']
        to = row['to']
        subject = row['subject']
        body = row['body']
        print(f'SENDING | {lead} | {to}', flush=True)
        result = subprocess.run(
            [sys.executable, str(sender), '--to', to, '--subject', subject, '--body', body],
            capture_output=True,
            text=True,
        )
        print(result.stdout.strip(), flush=True)
        if result.returncode != 0:
            print(result.stderr.strip(), flush=True)
            print(f'FAILED | {lead} | {to}', flush=True)
        else:
            print(f'SENT | {lead} | {to}', flush=True)


if __name__ == '__main__':
    main()

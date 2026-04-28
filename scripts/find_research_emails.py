import argparse
import csv
import os
import re
from urllib.parse import urljoin, unquote

import requests
from bs4 import BeautifulSoup

HOSTING_BLOCKLIST = (
    'podcasts.apple.com', 'open.spotify.com', 'spotify.com', 'podcasters.spotify.com',
    'libsyn.com', 'simplecast.com', 'buzzsprout.com', 'podbean.com', 'art19.com',
    'transistor.fm', 'megaphone.fm', 'blubrry.com', 'captivate.fm', 'rss.com',
    'spreaker.com', 'acast.com', 'pinecast.co', 'substack.com', 'soundcloud.com',
    'podserve.fm'
)
INVALID_DOMAINS = {'domain.com', 'example.com', 'sentry.wixpress.com'}
INVALID_SUFFIXES = ('.png', '.jpg', '.jpeg', '.gif', '.webp', '.svg')
COMMON_PATHS = ['', '/contact', '/contact-us', '/about', '/about-us', '/team', '/staff', '/careers', '/jobs']
EMAIL_RE = re.compile(r'[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}', re.I)
HEADERS = {'User-Agent': 'Mozilla/5.0'}


def clean_email(email: str) -> str:
    email = unquote((email or '').strip())
    if not email or '@' not in email:
        return ''
    email = re.sub(r'[^A-Z0-9._%+@\-].*$', '', email, flags=re.I)
    if email.lower().endswith(INVALID_SUFFIXES):
        return ''
    domain = email.split('@', 1)[1].lower()
    if domain in INVALID_DOMAINS:
        return ''
    if 'wixpress.com' in domain or 'sentry' in domain:
        return ''
    if domain.endswith('tvclub') or domain.endswith('tvguest') or domain.endswith('tvpr'):
        return ''
    if email.lower() == 'example@email.com':
        return ''
    return email


def is_real_site(url: str) -> bool:
    if not url:
        return False
    lower = url.lower()
    return not any(blocked in lower for blocked in HOSTING_BLOCKLIST)


def read_sent_sets(sent_paths):
    sent_leads = set()
    sent_emails = set()
    for path in sent_paths:
        if not path or not os.path.exists(path):
            continue
        with open(path, newline='', encoding='utf-8') as f:
            for row in csv.DictReader(f):
                lead = (row.get('lead') or '').strip().lower()
                to = (row.get('to') or '').strip().lower()
                if lead:
                    sent_leads.add(lead)
                if to:
                    sent_emails.add(to)
    return sent_leads, sent_emails


def main():
    parser = argparse.ArgumentParser(description='Find visible direct emails on research firm websites.')
    parser.add_argument('--leads', default=os.path.join('leadlists', 'qualitative_research_firms_2026-04-17.csv'))
    parser.add_argument('--sent', nargs='*', default=[
        os.path.join('leadlists', 'research_agency_sent_batch_2026-04-16.csv')
    ])
    parser.add_argument('--out', default=os.path.join('leadlists', 'research_email_candidates_2026-04-17.csv'))
    parser.add_argument('--limit', type=int, default=15)
    parser.add_argument('--timeout', type=float, default=10.0)
    args = parser.parse_args()

    sent_leads, sent_emails = read_sent_sets(args.sent)

    with open(args.leads, newline='', encoding='utf-8') as f:
        leads = list(csv.DictReader(f))

    candidates = []
    for row in leads:
        company_name = (row.get('company_name') or '').strip()
        website = (row.get('website') or '').strip()
        if not company_name or not is_real_site(website):
            continue
        if company_name.lower() in sent_leads:
            continue
        candidates.append(row)
        if len(candidates) >= args.limit:
            break

    results = []
    seen_pairs = set()

    for row in candidates:
        company_name = (row.get('company_name') or '').strip()
        website = (row.get('website') or '').strip()
        found = set()
        checked = set()
        print(f'CHECKING | {company_name} | {website}', flush=True)
        for path in COMMON_PATHS:
            url = urljoin(website, path)
            if url in checked:
                continue
            checked.add(url)
            try:
                r = requests.get(url, timeout=args.timeout, headers=HEADERS, verify=False, allow_redirects=True)
                if r.status_code >= 400:
                    continue
                for email in EMAIL_RE.findall(r.text):
                    cleaned = clean_email(email)
                    if cleaned:
                        found.add(cleaned)
                soup = BeautifulSoup(r.text, 'html.parser')
                for a in soup.find_all('a', href=True):
                    href = a.get('href', '')
                    if href.startswith('mailto:'):
                        cleaned = clean_email(href.replace('mailto:', '').split('?', 1)[0])
                        if cleaned:
                            found.add(cleaned)
            except Exception:
                continue
        for email in sorted(found):
            lower = email.lower()
            key = (company_name.lower(), lower)
            if lower in sent_emails or key in seen_pairs:
                continue
            seen_pairs.add(key)
            results.append({
                'company': company_name,
                'category': row.get('category', ''),
                'email': email,
                'website': website,
                'notes': row.get('notes', '')
            })
            print(f'FOUND | {company_name} | {email}', flush=True)

    with open(args.out, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=['company', 'category', 'email', 'website', 'notes'])
        writer.writeheader()
        writer.writerows(results)

    print(f'WROTE | {len(results)} | {args.out}', flush=True)


if __name__ == '__main__':
    main()
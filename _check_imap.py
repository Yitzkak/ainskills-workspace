import imaplib
import email
from email.header import decode_header
import sys

def decode_mime(s):
    if s is None:
        return ""
    parts = decode_header(s)
    result = []
    for part, charset in parts:
        if isinstance(part, bytes):
            try:
                result.append(part.decode(charset or 'utf-8', errors='replace'))
            except:
                result.append(part.decode('utf-8', errors='replace'))
        else:
            result.append(part)
    return ''.join(result)

def main():
    server = 'premium339.web-hosting.com'
    username = 'hello@scriptorfi.com'
    password = '4QCXV-Qule8;'

    try:
        mail = imaplib.IMAP4_SSL(server, 993)
        mail.login(username, password)
        mail.select('INBOX')

        # Search since May 21
        status, msgs = mail.search(None, 'SINCE', '21-May-2026')
        if status != 'OK':
            print("SEARCH FAILED")
            mail.logout()
            return

        ids = msgs[0].split()
        total = len(ids)
        print(f"Total emails since May 21: {total}")

        # Also check unseen
        status2, unseen = mail.search(None, 'UNSEEN')
        unseen_ids = unseen[0].split() if status2 == 'OK' and unseen[0] else []
        print(f"Unseen: {len(unseen_ids)}")

        # Fetch headers from the most recent 20
        if total > 0:
            recent = ids[-20:] if total > 20 else ids
            for mid in recent:
                status, data = mail.fetch(mid, '(FLAGS BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])')
                if status != 'OK':
                    continue
                raw = data[0][1]
                msg = email.message_from_bytes(raw)
                from_hdr = decode_mime(msg.get('From', ''))
                subject = decode_mime(msg.get('Subject', ''))
                date = decode_mime(msg.get('Date', ''))
                flags = data[0][0] if isinstance(data[0], tuple) else ''
                is_seen = b'\\Seen' in flags if isinstance(flags, bytes) else '\\Seen' in str(flags)

                # Filter: skip auto-replies, bounces, newsletters
                subj_lower = subject.lower()
                skip_keywords = ['undelivered', 'delivery status', 'mail delivery failed',
                                 'returned mail', 'autoreply', 'auto-reply', 'out of office',
                                 'automatic reply', 'newsletter', 'unsubscribe', 'instagram',
                                 'daily digest', 'weekly recap']
                is_auto = any(k in subj_lower for k in skip_keywords)
                from_lower = from_hdr.lower()
                is_bounce = 'mailer-daemon' in from_lower or 'postmaster' in from_lower

                label = '[SEEN]' if is_seen else '[NEW]'
                auto_label = ' [AUTO]' if is_auto or is_bounce else ''
                print(f"{label}{auto_label} From: {from_hdr} | Date: {date} | Subj: {subject[:80]}")

        mail.logout()
    except Exception as e:
        print(f"ERROR: {e}", file=sys.stderr)

if __name__ == '__main__':
    main()

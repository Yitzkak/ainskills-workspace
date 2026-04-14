import argparse
import json
import os
import smtplib
import ssl
import imaplib
import time
from email.message import EmailMessage
from email.utils import formatdate, make_msgid


def load_config(path: str):
    with open(path, 'r', encoding='utf-8') as f:
        return json.load(f)


def append_to_sent(imap_host, imap_port, username, password, sent_folder, msg_bytes):
    mail = imaplib.IMAP4_SSL(imap_host, imap_port)
    mail.login(username, password)
    try:
        status, _ = mail.select(sent_folder)
        if status != 'OK':
            raise RuntimeError(f'Could not select sent folder: {sent_folder}')
        status, _ = mail.append(sent_folder, '\\Seen', imaplib.Time2Internaldate(time.time()), msg_bytes)
        if status != 'OK':
            raise RuntimeError(f'Could not append to sent folder: {sent_folder}')
    finally:
        mail.logout()


def main():
    parser = argparse.ArgumentParser(description='Send an email and save a copy to IMAP Sent.')
    parser.add_argument('--config', default=os.path.join('state', 'email_runtime.json'))
    parser.add_argument('--to', required=True)
    parser.add_argument('--subject', required=True)
    parser.add_argument('--body', required=True)
    parser.add_argument('--from-name', default='Yitzkak')
    args = parser.parse_args()

    cfg = load_config(args.config)
    email_addr = cfg['email']
    password = cfg['password']
    smtp_host = cfg['smtp_host']
    smtp_port = int(cfg['smtp_port'])
    imap_host = cfg['imap_host']
    imap_port = int(cfg['imap_port'])
    sent_folder = cfg.get('sent_folder', 'INBOX.Sent')

    msg = EmailMessage()
    msg['From'] = f"{args.from_name} <{email_addr}>"
    msg['To'] = args.to
    msg['Subject'] = args.subject
    msg['Date'] = formatdate(localtime=True)
    msg['Message-ID'] = make_msgid(domain=email_addr.split('@', 1)[1])
    msg.set_content(args.body)

    msg_bytes = msg.as_bytes()

    ctx = ssl.create_default_context()
    with smtplib.SMTP_SSL(smtp_host, smtp_port, context=ctx, timeout=40) as s:
        s.login(email_addr, password)
        s.sendmail(email_addr, [args.to], msg_bytes)

    append_to_sent(imap_host, imap_port, email_addr, password, sent_folder, msg_bytes)
    print('SEND_OK')
    print(f'TO={args.to}')
    print(f'SUBJECT={args.subject}')
    print(f'SENT_FOLDER={sent_folder}')


if __name__ == '__main__':
    main()

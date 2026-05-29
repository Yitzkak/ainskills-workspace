const tls = require('tls');
const net = require('net');
const util = require('util');

const HOST = 'premium339.web-hosting.com';
const PORT = 993;
const USER = 'hello@scriptorfi.com';
const PASS = '4QCXV-Qule8;';

const sock = net.connect(PORT, HOST, () => {
  const ssl = tls.connect({ socket: sock, host: HOST }, () => {
    let buffer = '';
    let pendingResolve = null;
    let timeoutId = null;

    function onData(chunk) {
      buffer += chunk.toString();
      if (pendingResolve) {
        // Check for tagged response
        if (buffer.includes('\r\n') && (buffer.includes(' OK ') || buffer.includes(' BAD ') || buffer.includes(' NO '))) {
          clearTimeout(timeoutId);
          const resolve = pendingResolve;
          pendingResolve = null;
          resolve(buffer);
        }
      }
    }

    function sendCmd(tag, cmd) {
      return new Promise((resolve, reject) => {
        if (pendingResolve) reject(new Error('Command already in flight'));
        pendingResolve = resolve;
        buffer = '';
        timeoutId = setTimeout(() => {
          if (pendingResolve) {
            const r = pendingResolve;
            pendingResolve = null;
            r(buffer || 'TIMEOUT');
          }
        }, 4000);
        ssl.write(cmd + '\r\n');
      });
    }

    ssl.on('data', onData);

    // Wait for greeting
    setTimeout(async () => {
      try {
        // Skip greeting
        await new Promise(r => setTimeout(r, 300));
        buffer = '';

        // LOGIN
        let resp = await sendCmd('a001', 'a001 LOGIN hello@scriptorfi.com 4QCXV-Qule8;');
        if (!resp.includes('a001 OK')) {
          console.log('LOGIN FAILED:', resp.slice(0, 200));
          ssl.end();
          return;
        }
        console.log('LOGIN_OK');

        // SELECT INBOX
        buffer = '';
        resp = await sendCmd('a002', 'a002 SELECT INBOX');
        const exists = resp.match(/\* (\d+) EXISTS/);
        const unseen = resp.match(/\* (\d+) UNSEEN/);
        const total = exists ? parseInt(exists[1]) : 0;
        const unseenCount = unseen ? parseInt(unseen[1]) : 0;
        console.log('TOTAL:', total, 'UNSEEN:', unseenCount);

        // SEARCH for potential human replies (recent unseen)
        buffer = '';
        resp = await sendCmd('a003', 'a003 SEARCH UNSEEN SINCE 25-May-2026');
        const idMatch = resp.match(/\* SEARCH (.+?)\r\n/);
        const recentUnseen = idMatch ? idMatch[1].trim().split(' ') : [];
        console.log('RECENT_UNSEEN_IDS:', recentUnseen.join(','));

        // Fetch headers for messages 220-251 to find the UMN Center email
        if (total > 220) {
          buffer = '';
          resp = await sendCmd('a004', 'a004 FETCH 220:' + total + ' (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])');
          // Extract human-looking replies (not bounces, not newsletters)
          const lines = resp.split('\r\n');
          let currentFrom = '';
          let currentSubject = '';
          let currentDate = '';
          for (const line of lines) {
            if (line.startsWith('From: ')) {
              // Check previous message
              if (currentSubject && currentSubject.length > 0) {
                const skip = ['mail delivery', 'delivery status', 'returned mail', 'delivery failed',
                  'warning: message', 'couldn\'t be delivered', 'atomic habits', 'your message',
                  'newsletter', 'unsubscribe'];
                const isBounce = skip.some(k => currentSubject.toLowerCase().includes(k));
                const isMailer = currentFrom.toLowerCase().includes('mailer-daemon') ||
                  currentFrom.toLowerCase().includes('mail delivery') ||
                  currentFrom.toLowerCase().includes('postmaster');
                if (!isBounce && !isMailer) {
                  console.log('HUMAN_REPLY:', currentFrom, '|', currentSubject);
                }
                currentSubject = '';
              }
              currentFrom = line.replace('From: ', '').trim();
            } else if (line.startsWith('Subject: ')) {
              currentSubject = line.replace('Subject: ', '').trim();
            } else if (line.startsWith('Date: ')) {
              currentDate = line.replace('Date: ', '').trim();
            }
          }
        }

        // LOGOUT
        await sendCmd('a005', 'a005 LOGOUT');
        console.log('DONE');
        ssl.end();
      } catch (e) {
        console.log('ERROR:', e.message);
        ssl.end();
      }
    }, 500);
  });
});

sock.on('error', (e) => console.log('SOCKET ERROR:', e.message));

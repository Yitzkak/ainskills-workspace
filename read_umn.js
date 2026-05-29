const tls = require('tls');
const net = require('net');

const HOST = 'premium339.web-hosting.com';
const USER = 'hello@scriptorfi.com';
const PASS = '4QCXV-Qule8;';

const sock = net.connect(993, HOST, () => {
  const ssl = tls.connect({ socket: sock, host: HOST }, () => {
    let buffer = '';
    let pendingResolve = null;

    function onData(chunk) {
      buffer += chunk.toString();
      if (pendingResolve) {
        if (buffer.includes(' OK ') || buffer.includes(' BAD ') || buffer.includes(' NO ')) {
          const r = pendingResolve; pendingResolve = null; r(buffer);
        }
      }
    }

    function cmd(tag, c) {
      return new Promise(r => {
        pendingResolve = r;
        buffer = '';
        setTimeout(() => { if (pendingResolve) { pendingResolve(buffer || 'TIMEOUT'); pendingResolve = null; } }, 5000);
        ssl.write(c + '\r\n');
      });
    }

    ssl.on('data', onData);

    setTimeout(async () => {
      try {
        await new Promise(r => setTimeout(r, 300));
        buffer = '';

        // Find UMN message
        let resp = await cmd('a001', 'a001 LOGIN hello@scriptorfi.com ' + PASS);
        if (!resp.includes('a001 OK')) { console.log('LOGIN FAILED'); ssl.end(); return; }

        await cmd('a002', 'a002 SELECT INBOX');

        // Find the UMN message by searching for text in body
        resp = await cmd('a003', 'a003 SEARCH TEXT "Center for Writing"');
        const idMatch = resp.match(/\* SEARCH (.+?)\r\n/);
        const ids = idMatch ? idMatch[1].trim().split(' ') : [];
        console.log('UMN_IDS:', ids.join(','));
        
        if (ids.length > 0) {
          // Fetch the body of the UMN message (first result)
          resp = await cmd('a004', 'a004 FETCH ' + ids[0] + ' (BODY[])');
          console.log('=== FULL MESSAGE ===');
          console.log(resp);
          console.log('=== END ===');
        }

        await cmd('a005', 'a005 LOGOUT');
        ssl.end();
      } catch(e) { console.log('ERROR:', e.message); ssl.end(); }
    }, 500);
  });
});
sock.on('error', e => console.log('SOCKET ERROR:', e.message));

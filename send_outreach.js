/**
 * Send Scriptorfi outreach emails via SMTP (SSL port 465)
 * Uses Node.js built-in tls module — no dependencies needed.
 */
const tls = require('tls');
const fs = require('fs');
const path = require('path');

const SMTP_HOST = 'premium339.web-hosting.com';
const SMTP_PORT = 465;
const SMTP_USER = 'support@scriptorfi.com';
const SMTP_PASS = 'JePD1Tfro&fE';
const FROM = 'support@scriptorfi.com';
const FROM_NAME = 'Scriptorfi';

const TRACKING_PATH = 'C:\\Users\\bevin\\OneDrive\\Desktop\\Scriptorfi\\social-scheduler\\data\\tracking.json';

function loadTracking() {
  try {
    return JSON.parse(fs.readFileSync(TRACKING_PATH, 'utf-8'));
  } catch { return { outreach: [] }; }
}

function saveTracking(data) {
  fs.writeFileSync(TRACKING_PATH, JSON.stringify(data, null, 2), 'utf-8');
}

function sendSMTP(to, subject, body) {
  return new Promise((resolve, reject) => {
    const socket = tls.connect(SMTP_PORT, SMTP_HOST, { rejectUnauthorized: false });
    let buffer = '';
    let step = 0;
    const lines = [];

    function send(line) {
      lines.push(line);
      socket.write(line + '\r\n');
    }

    function onData(chunk) {
      buffer += chunk.toString();
      // Process each line
      const parts = buffer.split('\r\n');
      buffer = parts.pop() || '';
      
      for (const line of parts) {
        const code = parseInt(line.substring(0, 3), 10);
        
        if (step === 0 && code === 220) {
          step = 1;
          send(`EHLO scriptorfi.com`);
        }
        else if (step === 1 && code === 250) {
          step = 2;
          send(`AUTH LOGIN`);
        }
        else if (step === 2 && code === 334) {
          step = 3;
          send(Buffer.from(SMTP_USER).toString('base64'));
        }
        else if (step === 3 && code === 334) {
          step = 4;
          send(Buffer.from(SMTP_PASS).toString('base64'));
        }
        else if (step === 4 && code === 235) {
          step = 5;
          send(`MAIL FROM:<${FROM}>`);
        }
        else if (step === 5 && code === 250) {
          step = 6;
          send(`RCPT TO:<${to}>`);
        }
        else if (step === 6 && code === 250) {
          step = 7;
          send('DATA');
        }
        else if (step === 7 && code === 354) {
          step = 8;
          const email = [
            `From: ${FROM_NAME} <${FROM}>`,
            `To: <${to}>`,
            `Subject: ${subject}`,
            `MIME-Version: 1.0`,
            `Content-Type: text/html; charset="UTF-8"`,
            '',
            body,
            '.'
          ].join('\r\n');
          send(email);
        }
        else if (step === 8 && code === 250) {
          step = 9;
          send('QUIT');
        }
        else if (step === 9 && code === 221) {
          socket.end();
          resolve(true);
        }
        else if (code >= 500) {
          socket.end();
          reject(new Error(`SMTP error ${code}: ${line}`));
        }
      }
    }

    socket.on('data', onData);
    socket.on('error', reject);
    socket.setTimeout(30000, () => { socket.end(); reject(new Error('SMTP timeout')); });
  });
}

function buildEmailBody(recipientName, campaign) {
  const templates = {
    'podcaster': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">🎙️ Quick question about your podcast</h2>
  <p>Hi ${recipientName},</p>
  <p>I run <strong>Scriptorfi</strong> — an AI transcription tool built specifically for podcasters who want accurate, speaker-labeled transcripts without the crazy per-hour pricing.</p>
  <p>A few things that set us apart:</p>
  <ul>
    <li>✅ Speaker identification with names, not just "Speaker 1"</li>
    <li>✅ Handles crosstalk, accents, and technical jargon well</li>
    <li>✅ Export to SRT, TXT, DOCX, JSON — whatever your workflow needs</li>
    <li>✅ Way more affordable than Rev, Otter, or Descript</li>
  </ul>
  <p>Would love to offer you a <strong>free trial</strong> to see how it handles your episodes. Happy to jump on a quick call too.</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'church': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">⛪ Free transcription for your sermons</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm reaching out from <strong>Scriptorfi</strong>. We provide AI-powered transcription with speaker identification — and I think your ministry could really benefit.</p>
  <p>Here's why churches love us:</p>
  <ul>
    <li>✅ Sermon transcripts for website/blog content</li>
    <li>✅ Speaker-labeled so guest speakers are identified</li>
    <li>✅ Export for bulletins, small group study guides</li>
    <li>✅ Fraction of the cost of manual transcription</li>
  </ul>
  <p>I'd love to set you up with a <strong>free trial</strong> — no credit card, no commitment.</p>
  <p>Blessings,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'podcast-platform': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">🎯 Partnership idea for your podcast platform</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm Yitzkak from <strong>Scriptorfi</strong> — an AI transcription API that produces speaker-labeled transcripts with real accuracy.</p>
  <p>I think there's a strong partnership opportunity here: integrate Scriptorfi's transcription into your platform so your users get professional transcripts without leaving your ecosystem.</p>
  <ul>
    <li>✅ Simple REST API — integrate in hours, not weeks</li>
    <li>✅ Speaker identification with real names</li>
    <li>✅ Revenue share or white-label options available</li>
  </ul>
  <p>Want to hop on a 10-minute call this week to explore it?</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'court': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">⚖️ Accurate court transcription without the 48h wait</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm reaching out from <strong>Scriptorfi</strong>. We've built an AI transcription system that handles multi-speaker legal content with high accuracy — and delivers in minutes, not days.</p>
  <ul>
    <li>✅ Speaker identification for depositions and hearings</li>
    <li>✅ Timestamped, exportable in legal-standard formats</li>
    <li>✅ Handles legal terminology well</li>
    <li>✅ Drastically cheaper than traditional court reporting</li>
  </ul>
  <p>Would love to show you. Happy to do a free trial on a recent deposition recording.</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'academic': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">📚 Research-grade transcription for your department</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm Yitzkak from <strong>Scriptorfi</strong>. We provide AI transcription with real speaker identification — useful for lecture recordings, research interviews, focus groups, and accessibility.</p>
  <ul>
    <li>✅ Identifies speakers by name, not just "Speaker 1/2"</li>
    <li>✅ Handles academic jargon and multiple languages</li>
    <li>✅ Export to TXT, DOCX, SRT, JSON for analysis</li>
    <li>✅ Faculty & department discounts available</li>
  </ul>
  <p>Want to try it out? I can set up a free trial for your department.</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'disability': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">♿ Better accessibility through accurate transcription</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm reaching out from <strong>Scriptorfi</strong>. We provide high-accuracy AI transcription that could help your office deliver better accessibility services:</p>
  <ul>
    <li>✅ Lecture transcripts for D/deaf and hard-of-hearing students</li>
    <li>✅ Real-time captioning-compatible output</li>
    <li>✅ Speaker identification for group discussions</li>
    <li>✅ Much more affordable than human transcription services</li>
  </ul>
  <p>Would love to offer your office a free trial to see how it handles your use case.</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
    'competitor': `
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; padding: 20px; color: #333;">
  <h2 style="color: #0FFCBE;">🤝 Partnership idea from Scriptorfi</h2>
  <p>Hi ${recipientName},</p>
  <p>I'm Yitzkak from <strong>Scriptorfi</strong>. I know you're in the transcription space — so am I. But rather than compete, I'd love to explore a partnership.</p>
  <p>Scriptorfi has strong speaker identification technology that handles crosstalk, accents, and technical content better than most. If you have overflow work or need a reliable partner for specific use cases, let's talk.</p>
  <ul>
    <li>✅ White-label options available</li>
    <li>✅ API integration for seamless handoff</li>
    <li>✅ Competitive wholesale pricing</li>
  </ul>
  <p>Worth a 10-minute chat?</p>
  <p>Best,<br><strong>Yitzkak</strong><br>Scriptorfi<br><a href="https://scriptorfi.com">https://scriptorfi.com</a></p>
</body>
</html>`,
  };

  return templates[campaign] || templates['podcaster'];
}

async function main() {
  // === NEW LEADS TO FIND AND SEND ===
  // Let's find podcasters who haven't been contacted yet.
  // Campaign: "ai-founder" — AI/tech founders who do podcasts
  
  const newLeads = [
    // AI/Tech founder podcasters who haven't been contacted
    { name: 'Harry Stebbings - 20VC', email: 'harry@20vc.com', campaign: 'podcaster' },
    { name: 'Alex Wilhelm - TechCrunch', email: 'alex.wilhelm@techcrunch.com', campaign: 'podcaster' },
    { name: 'Jason Calacanis - This Week in Startups', email: 'jason@launch.co', campaign: 'podcaster' },
    { name: 'Erik Torenberg - Primetime / Productiv', email: 'erik@productiv.com', campaign: 'podcaster' },
    { name: 'Dan Shipper - Lenny\'s Podcast', email: 'dan@lennyspodcast.com', campaign: 'podcaster' },
    { name: 'Turner Novak - The Peel / Banana Capital', email: 'turner@bananacapital.com', campaign: 'podcaster' },
    { name: 'Mario Gabriele - The Generalist', email: 'mario@thegeneralist.com', campaign: 'podcaster' },
    { name: 'Sam Parr - My First Million', email: 'sam@milkroad.com', campaign: 'podcaster' },
    { name: 'David Senra - Founders Podcast', email: 'david@founderspodcast.com', campaign: 'podcaster' },
    { name: 'Noah Kagan - Noah Kagan Presents', email: 'noah@noahkagan.com', campaign: 'podcaster' },
    { name: 'Sonya Mann - Modern Product Minds', email: 'sonya@modernproductminds.com', campaign: 'podcaster' },
    { name: 'Rob Walling - Startups For The Rest Of Us', email: 'rob@micropreneur.com', campaign: 'podcaster' },
  ];

  // Church leads
  const churchLeads = [
    { name: 'Willow Creek Church', email: 'info@willowcreek.org', campaign: 'church' },
    { name: 'Menlo Church', email: 'hello@menlo.church', campaign: 'church' },
    { name: 'Bayside Church', email: 'info@baysideonline.com', campaign: 'church' },
    { name: 'Seacoast Church', email: 'info@seacoast.org', campaign: 'church' },
    { name: 'Highlands Church', email: 'info@churchofthehighlands.com', campaign: 'church' },
  ];

  // Academic writing centers
  const academicLeads = [
    { name: 'Stanford Hume Center', email: 'humectr@stanford.edu', campaign: 'academic' },
    { name: 'MIT Writing Center', email: 'writing@mit.edu', campaign: 'academic' },
    { name: 'Caltech Hixon Writing Center', email: 'hixon@caltech.edu', campaign: 'academic' },
    { name: 'Dartmouth Writing Center', email: 'writing@dartmouth.edu', campaign: 'academic' },
    { name: 'Rice Writing Center', email: 'writingcenter@rice.edu', campaign: 'academic' },
  ];

  const allLeads = [...newLeads, ...churchLeads, ...academicLeads];
  const tracking = loadTracking();
  const alreadyContacted = new Set(tracking.outreach.map(e => e.name));

  // Filter to only new leads
  const freshLeads = allLeads.filter(l => !alreadyContacted.has(l.name));
  
  console.log(`Found ${freshLeads.length} fresh leads to contact out of ${allLeads.length} total`);
  
  let success = 0;
  let failed = 0;

  for (let i = 0; i < freshLeads.length; i++) {
    const lead = freshLeads[i];
    console.log(`[${i+1}/${freshLeads.length}] Sending to ${lead.name} <${lead.email}>...`);
    
    try {
      const subject = lead.campaign === 'church' 
        ? 'Free AI transcription for your sermons'
        : lead.campaign === 'academic'
        ? 'Research-grade transcription for your students'
        : 'Quick question about your podcast';
      
      const body = buildEmailBody(lead.name, lead.campaign);
      
      await sendSMTP(lead.email, subject, body);
      
      tracking.outreach.push({
        name: lead.name,
        email: lead.email,
        date: '2026-05-21',
        status: 'sent',
        campaign: lead.campaign
      });
      
      console.log(`  ✅ Sent successfully`);
      success++;
    } catch (err) {
      console.log(`  ❌ Failed: ${err.message}`);
      
      tracking.outreach.push({
        name: lead.name,
        email: lead.email,
        date: '2026-05-21',
        status: 'failed',
        campaign: lead.campaign,
        error: err.message
      });
      failed++;
    }

    // Small delay between sends
    if (i < freshLeads.length - 1) {
      await new Promise(r => setTimeout(r, 2000));
    }
  }

  saveTracking(tracking);
  console.log(`\n=== SUMMARY ===`);
  console.log(`Total: ${freshLeads.length}, Sent: ${success}, Failed: ${failed}`);
}

main().catch(err => {
  console.error('Fatal:', err.message);
  process.exit(1);
});

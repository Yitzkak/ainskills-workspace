---
name: ainskills-article-publisher
description: End-to-end article production for ainskills.com. Covers topic research, full article writing, featured image generation via Google Gemini, and publishing to WordPress via REST API. Use when the user wants to produce and publish one or more blog posts on ainskills.com from scratch or from a seed idea.
---

# ainskills.com Article Publisher

Full pipeline: research → write → image → publish.

## Credentials (store once, never print)

```bash
openclaw config set secrets.ainskills_wp_user     "ainskills"
openclaw config set secrets.ainskills_wp_app_password "GKw6 nB8B 3nw5 OR7B ikMI Js9g"
```

Verify they are set before proceeding:
```bash
openclaw config get secrets.ainskills_wp_user
openclaw config get secrets.ainskills_wp_app_password
```

REST API base URL: `https://ainskills.com/wp-json/wp/v2`
Auth header: `Authorization: Basic base64(user:app_password)`

---

## Phase 1 — Topic Research

### 1a. Understand the existing content gap

Fetch the current post list via REST API and identify what topics are already covered:

```bash
curl -s "https://ainskills.com/wp-json/wp/v2/posts?per_page=100&_fields=id,title,slug,status&status=publish" \
  -u "$(openclaw config get secrets.ainskills_wp_user):$(openclaw config get secrets.ainskills_wp_app_password)"
```

Parse the returned titles and slugs. Build a mental map of covered topics so the new article does not duplicate them.

### 1b. Research the target topic

For any topic the user provides (or that you suggest), do the following before writing:

1. **SERP intent check** — Fetch the top 3–5 Google results for `"<topic> site:ainskills.com OR site:google.com"` using `openclaw web fetch` or the browser tool. Identify:
   - What questions the audience is asking
   - What format dominates (listicle, how-to, explainer, comparison)
   - Approximate word count of top-ranking competitors

2. **Keyword anchor** — Identify the primary keyword and 3–5 supporting LSI keywords the article should naturally contain.

3. **Outline proposal** — Draft an H1 + H2 outline (5–8 sections) before writing. Show it to the user and ask for approval or changes before proceeding to Phase 2.

### 1c. Topic suggestion (when user has no specific idea)

If the user says "suggest a topic", follow this priority order:
1. AI/ML concepts that are trending but not yet on ainskills.com (check existing slugs first).
2. "How does X work" explainers for tools or techniques in the AI space (RAG, agents, fine-tuning, embeddings, prompt engineering, quantization, etc.).
3. Practical tutorials: "How to run X locally", "How to use X API", "X vs Y compared".

Always propose 3 candidate topics with a one-sentence rationale each, then let the user pick.

---

## Phase 2 — Write the Article

### Style and structure rules (ainskills.com voice)

- **Tone**: clear, practical, curious — not corporate, not fluffy. Write for a developer-curious reader who is new to ML/AI but not afraid of technical detail.
- **Reading level**: aim for ~Grade 9–10 (Flesch-Kincaid). Short sentences. Active voice.
- **Length**: 1200–2000 words for most explainer posts; 800–1200 for concept primers; 2000+ for deep-dive tutorials.
- **Structure**:
  - H1: article title (also the `<title>` tag)
  - Intro paragraph: hook + what the reader will learn (no "In this article we will…" opener)
  - H2 sections with optional H3 sub-sections
  - Each H2 section: 150–350 words
  - Conclusion: practical next step or call to action
- **No fluff**: no filler phrases like "In today's rapidly evolving landscape…" or "It's worth noting that…"
- **Code blocks**: use fenced triple-backtick blocks with language tag when showing code or CLI commands.
- **Links**: use relative slug links for internal ainskills.com links; use `target="_blank" rel="noopener"` on external links in the HTML version.

### HTML vs Markdown

- Draft in **Markdown** for review; convert to **HTML** for the WordPress REST API payload.
- WordPress accepts raw HTML in the `content` field. Strip the outer `<html>/<body>` wrapper — send only the inner content HTML.
- Wrap code blocks in `<pre><code class="language-X">…</code></pre>`.
- Paragraph tags: wrap each paragraph in `<p>…</p>`.

### SEO fields to populate

| Field | Rule |
|-------|------|
| `title` | Primary keyword near the front; under 60 chars |
| `slug` | Lowercase, hyphenated; primary keyword; max 5–6 words |
| `excerpt` | 1–2 sentence summary; 130–155 chars; include primary keyword |
| `categories` | Match an existing WP category ID (fetch list below) |
| `tags` | 3–5 tag slugs matching existing or new tags |
| `featured_media` | Set after Phase 3 |

Fetch existing categories:
```bash
curl -s "https://ainskills.com/wp-json/wp/v2/categories?per_page=50" \
  -u "$(openclaw config get secrets.ainskills_wp_user):$(openclaw config get secrets.ainskills_wp_app_password)"
```

### Draft approval gate

Show the full Markdown draft to the user. Do **not** proceed to Phase 3 or 4 until the user says "looks good", "approved", or equivalent. Accept and apply any edits the user requests.

---

## Phase 3 — Generate Featured Image via Google Gemini

### Setup

Open Google Gemini in the browser tool:

```
open https://gemini.google.com/app
```

Verify the user is signed in (the page should show their name/avatar, not a sign-in prompt). If not signed in, pause and ask the user to sign in, then resume.

### Image prompt rules

- Always start a **new conversation** (navigate to `https://gemini.google.com/app`) for each image — do not reuse a chat that generated a previous image.
- Start the prompt with `"Create an image:"`.
- Keep the prompt under 200 characters.
- End with `"wide 16:9 format"` to get landscape orientation.
- Avoid ultra-complex compositions that cause Gemini to time out (e.g., more than 3 distinct objects with detailed backgrounds).
- Do not request text/words in the image — Gemini renders them unreliably.

### Prompt formula

```
Create an image: <core visual concept>, <mood/style descriptor>, <color palette hint>, wide 16:9 format
```

Examples for common article types:

| Article type | Example prompt |
|---|---|
| Explainer (concept) | `Create an image: glowing neural network nodes on dark background, abstract and clean, blue-purple gradient, wide 16:9 format` |
| How-to / tutorial | `Create an image: laptop screen showing terminal with green text output, dark home office, focused developer atmosphere, wide 16:9 format` |
| Comparison | `Create an image: two glowing orbs facing each other on dark background, one blue one orange, minimal tech aesthetic, wide 16:9 format` |
| Data/ML pipeline | `Create an image: data pipeline with glowing arrows flowing between database cylinders and a model output card, dark background, wide 16:9 format` |
| SEO / content | `Create an image: upward trending glowing chart on dark background with editorial laptop beside it, red accent, minimal design, wide 16:9 format` |

### Generation flow

1. Type the prompt into the Gemini input and press Enter.
2. Wait for the page title to change from `"Google Gemini"` or `"‎Google Gemini"` to something else — this signals generation is complete.
3. Click the `"Download full size image"` button (aria-label contains "Download full size").
4. The file downloads to `C:\Users\bevin\Downloads\` as `Gemini_Generated_Image_*.png` or as a `.tmp` file (check the first 4 bytes: `89 50 4E 47` = PNG).
5. Move the file to `C:\Users\bevin\Desktop\featured-images\<post-slug>.png`.

### Automation snippet (Playwright)

```js
// Navigate to new Gemini chat
await page.goto('https://gemini.google.com/app');
await page.waitForSelector('div[contenteditable="true"]', { timeout: 10000 });
const input = await page.$('div[contenteditable="true"]');
await input.click();
await page.keyboard.type('Create an image: <YOUR PROMPT HERE>, wide 16:9 format');
await page.keyboard.press('Enter');

// Wait for generation (title changes when done)
for (let i = 0; i < 60; i++) {
  await page.waitForTimeout(3000);
  const title = await page.title();
  if (title !== 'Google Gemini' && title !== '\u200eGoogle Gemini') {
    const hasDl = !!(await page.$('button[aria-label*="Download"]'));
    if (hasDl) {
      await page.click('button[aria-label*="Download"]');
      await page.waitForTimeout(5000);
      break;
    }
  }
}
```

### Move the downloaded file (PowerShell)

```powershell
# Find newest PNG or .tmp file in Downloads (Gemini saves as .tmp with PNG magic bytes)
$f = Get-ChildItem "C:\Users\bevin\Downloads" |
     Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-5) } |
     Sort-Object LastWriteTime -Descending |
     Select-Object -First 1

$magic = [System.IO.File]::ReadAllBytes($f.FullName) | Select-Object -First 4
if ($magic[0] -eq 0x89) {
  $dest = "C:\Users\bevin\Desktop\featured-images\<post-slug>.png"
  Move-Item $f.FullName $dest -Force
  Write-Host "Saved: $dest"
}
```

---

## Phase 4 — Publish to WordPress

### 4a. Upload the featured image to the media library

```powershell
$u = (openclaw config get secrets.ainskills_wp_user)
$pw = (openclaw config get secrets.ainskills_wp_app_password)
$creds = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${u}:${pw}"))
$authH = @{ Authorization = "Basic $creds" }
$base  = "https://ainskills.com/wp-json/wp/v2"

$file  = "C:\Users\bevin\Desktop\featured-images\<post-slug>.png"
$fname = [System.IO.Path]::GetFileName($file)
$bytes = [System.IO.File]::ReadAllBytes($file)

$uh = $authH + @{
  "Content-Type"        = "image/png"
  "Content-Disposition" = "attachment; filename=`"$fname`""
}

$media = Invoke-RestMethod -Uri "$base/media" -Method Post -Headers $uh -Body $bytes
Write-Host "Media ID: $($media.id)"
```

Note the returned `$media.id` — you need it in 4b.

### 4b. Create the post (draft first, then publish)

```powershell
$body = @{
  title          = "ARTICLE TITLE"
  content        = "FULL HTML CONTENT"
  excerpt        = "130-155 char SEO excerpt"
  slug           = "post-slug-here"
  status         = "draft"          # Change to "publish" after user approval
  featured_media = <MEDIA_ID>       # From step 4a
  categories     = @(<CATEGORY_ID>) # Array of WP category IDs
  tags           = @()              # Array of WP tag IDs (create tags first if needed)
} | ConvertTo-Json -Depth 3

$ph = $authH + @{ "Content-Type" = "application/json" }
$post = Invoke-RestMethod -Uri "$base/posts" -Method Post -Headers $ph -Body $body
Write-Host "Post created: $($post.link)"
Write-Host "Edit URL: https://ainskills.com/wp-admin/post.php?post=$($post.id)&action=edit"
```

### 4c. Create tags (if new)

```powershell
$tag = @{ name = "tag-name"; slug = "tag-slug" } | ConvertTo-Json
$t = Invoke-RestMethod -Uri "$base/tags" -Method Post `
     -Headers ($authH + @{ "Content-Type"="application/json" }) -Body $tag
Write-Host "Tag ID: $($t.id)"
```

### 4d. Promote draft to published

After the user reviews the draft at the edit URL:

```powershell
$updateBody = @{ status = "publish" } | ConvertTo-Json
Invoke-RestMethod -Uri "$base/posts/<POST_ID>" -Method Post `
  -Headers ($authH + @{ "Content-Type"="application/json" }) -Body $updateBody |
  Select-Object id, link, status
```

Report the final live URL to the user.

---

## Default end-to-end workflow

Run these phases in order. **Pause for user approval between Phase 2 and Phase 3**, and between Phase 4b (draft) and Phase 4d (publish).

```
Phase 1: Research
  → Fetch existing posts to avoid duplicates
  → Research the topic (SERP, outline)
  → Present outline to user → WAIT FOR APPROVAL

Phase 2: Write
  → Draft full article in Markdown
  → Show draft to user → WAIT FOR APPROVAL / EDITS

Phase 3: Image
  → Build Gemini prompt from article title/topic
  → Open new Gemini chat, generate image, download
  → Move file to C:\Users\bevin\Desktop\featured-images\<slug>.png

Phase 4: Publish
  → Upload image to WP media (get media_id)
  → POST to WP /posts with status=draft (get post_id, edit URL)
  → Show user the draft preview link → WAIT FOR APPROVAL
  → Set status=publish
  → Report live URL
```

---

## Error handling

| Situation | Action |
|---|---|
| Gemini still generating after 3 minutes | Navigate away, start a new chat, use a shorter/simpler prompt |
| Gemini returns text instead of image | The prompt was rejected; rephrase avoiding disallowed content |
| WP REST API 401 | Re-check app password; run `openclaw config set secrets.ainskills_wp_app_password` again |
| WP REST API 403 | The WP user may lack Editor/Admin role; confirm in WP admin |
| Image downloads as `.tmp` | Normal — check magic bytes `89 50 4E 47`; rename to `.png` and proceed |
| Post published with no featured image | Set `featured_media` via PATCH after the fact using the media_id |

---

## Known site facts (ainskills.com)

- CMS: WordPress (REST API enabled)
- Theme: `astra-ai-child` (parent: Astra)
- CSS vars: `--red: #E03B1F`, `--ink: #111111`, `--bg: #FAFAF8`, `--font-serif: 'Lora'`, `--font-ui: 'Outfit'`
- WP app password user: `ainskills` (stored in `secrets.ainskills_wp_user`)
- Featured images folder (local): `C:\Users\bevin\Desktop\featured-images\`
- Image format: PNG preferred (1.5–2.5 MB from Gemini is fine; WP resizes on serve)
- Existing categories: fetch fresh via `/wp-json/wp/v2/categories` — do not hardcode IDs
- Post IDs 142–147 already have featured images as of May 2026; do not overwrite them

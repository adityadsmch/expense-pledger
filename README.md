# Pocket Ledger

A personal expense and income tracker that installs on your iPhone like an app and works offline.

## What's in this folder

| File | What it does |
|---|---|
| `index.html` | The whole app: page, styles and code in one file |
| `manifest.webmanifest` | App name, colours and icons for "Add to Home Screen" |
| `service-worker.js` | Saves the app on your phone so it opens without internet |
| `icons/` | Home-screen icons (`apple-touch-icon.png` is the one iPhone uses) |

## Features

- Add expenses and income with amount, category, note and date
- Tap any entry to edit it or delete it
- Week / Month / Year views with ‹ › to move between periods
- Spent, Income and Left over totals, each compared with the previous period
- Pie charts for expenses by category and income by source
- Add, rename, recolour and delete categories (Edit next to Category)
- Search and filter entries by category
- Currency picker (₹, $, €, £ and more)
- **Backup**: save a backup file, export a spreadsheet (CSV), restore from a backup
- Works offline once opened the first time

## Your data

Everything is saved **only on the device** you're using (in the browser's storage). Nothing is sent anywhere.

- Use **Backup → Save backup file** now and then. On iPhone, choose **Save to Files** in the share sheet.
- To move to a new phone: save a backup on the old one, open the app on the new one, then **Backup → Restore from backup**.
- Deleting the home-screen app, or clearing Safari's website data, erases the entries on that phone. Keep a backup.

## Put it on your iPhone

iPhone only installs web apps from an **https** address, so the folder needs to be online first. Pick one of these (all free):

### Option A: Netlify Drop (easiest, no account needed to try)
1. On your computer, go to <https://app.netlify.com/drop>.
2. Drag this whole **expense manager** folder onto the page.
3. You get an address like `https://something.netlify.app`. Sign up (free) if you want to keep it permanently.

### Option B: GitHub Pages
1. Create a new public repository on GitHub and upload all the files in this folder (keep the `icons` folder).
2. In the repository, open **Settings → Pages**, choose **Deploy from a branch**, branch `main`, folder `/ (root)`, and save.
3. After a minute your app is at `https://<your-username>.github.io/<repository-name>/`.

### Then, on the iPhone
1. Open the address in **Safari** (it must be Safari for Add to Home Screen).
2. Tap the **Share** button (square with an arrow).
3. Tap **Add to Home Screen**, then **Add**.
4. Open **Pocket Ledger** from your home screen. It runs full screen like a normal app, and works without internet after this first open.

## Try it on your computer first

```bash
cd "expense manager"
python3 -m http.server 8000
```

Then open <http://localhost:8000> in your browser. (Opening `index.html` by double-clicking works too, but offline mode only switches on when served from a web address.)

## Updating the app later

1. Change `index.html` (or other files).
2. In `service-worker.js`, bump `VERSION` (for example `pocket-ledger-v1` → `pocket-ledger-v2`).
3. Upload the folder again. Phones pick up the new version the next time the app is opened with internet (close and reopen it once if you don't see the change).

Your saved entries are kept across updates.

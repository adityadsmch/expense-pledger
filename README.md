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

## Mac app

The `mac-app` folder has a native Mac version: **Pocket Ledger.app**.

- **Install:** drag `mac-app/Pocket Ledger.app` into your **Applications** folder, then open it (or drag it to the Dock).
- **Works offline.** Everything is built in. (With internet it uses the Poppins and Inter fonts; offline it falls back to the Mac's system font.)
- **Your entries** are saved in `~/Library/Application Support/Pocket Ledger/ledger.json` and kept when you update the app.
- **Backup:** "Save backup file" and "Export spreadsheet" open the normal Mac Save dialog. "Restore from backup" opens the normal Open dialog.
- **Shortcuts:** ⌘Q quit, ⌘W close, ⌘+ / ⌘− / ⌘0 zoom, ⌃⌘F full screen, and ⌘C / ⌘V in text boxes.
- The Mac and iPhone keep separate data. Move entries between them with **Backup → Save backup file** on one and **Restore from backup** on the other.

**Rebuilding after you change `index.html`** (needs Xcode, which is already on this Mac):

```bash
cd "expense manager/mac-app" && ./build.sh
```

Then copy the new `Pocket Ledger.app` into Applications again, replacing the old one. Your entries stay.

## iPhone app (native)

The `ios-app` folder is an Xcode project for a real iPhone app: **Pocket Ledger**. It's the same app as the home-screen version, but:

- Your entries are also saved in the app's own file (`ledger.json`), so clearing Safari's website data can't erase them, and they're included in your iPhone/iCloud backup.
- It works fully offline from the first open, and runs on iPhone and iPad.
- "Save backup file" and "Export spreadsheet" open the share sheet (Save to Files, AirDrop, WhatsApp…).

**Put it on your iPhone** (with a cable, using the Xcode already on this Mac):

1. Open `ios-app/PocketLedger.xcodeproj` in Xcode.
2. Click **PocketLedger** at the top of the left sidebar → **Signing & Capabilities** → **Team** → choose your Apple ID (**Add an Account…** the first time). If Xcode says the bundle identifier is taken, change it to something of your own, e.g. `com.yourname.pocketledger`.
3. Plug in your iPhone, unlock it, and tap **Trust**. On the iPhone, turn on **Settings → Privacy & Security → Developer Mode** (it restarts once).
4. In Xcode's top bar, pick your iPhone as the device and press **▶ Run**.
5. The first time, on the iPhone go to **Settings → General → VPN & Device Management**, tap your Apple ID and **Trust**. Then open Pocket Ledger.

With a free Apple ID the app stops opening after **7 days**. Plug in and press ▶ Run again to renew it; your entries stay. A paid Apple Developer account ($99/year) makes it last a year and allows TestFlight/App Store.

**After changing `index.html`**, just press ▶ Run again: Xcode copies the latest web app into the iPhone app automatically.

The native iPhone app, the home-screen version and the Mac app each keep separate data. Move entries between them with **Backup → Save backup file** and **Restore from backup**.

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

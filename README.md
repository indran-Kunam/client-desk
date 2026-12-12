# Client Desk

A small Windows program for a mortgage agent's client book: renewal call reminders (3 months before maturity), birthdays, lawyer details, current and future LTV, prime-based variable rates, and commission by month and year to date. It can read a Velocity mortgage application PDF and fill in a new client for you.

It runs offline in a Microsoft Edge app window. **Client data never goes into this repository or onto the internet.** It is saved in a folder you choose on your computer.

## Install on a Windows computer

1. Download this repository: on GitHub click **Code → Download ZIP**, then right-click the ZIP → **Extract All…** to a permanent place, e.g. `C:\Programs\client-desk` (not your Downloads folder).
2. Double-click **`Install.bat`**. It puts a **Client Desk** shortcut on your Desktop and in the Start menu.
3. Open **Client Desk**. The first time, click **Choose folder** and pick (or create) the folder for your data, e.g. `Documents\Client Desk Data`.

Each time you start Client Desk, click **Open my data** to allow it to use that folder again (a Windows/Edge security step).

No install? You can also double-click **`Client Desk.bat`**.

## Phone + computer app (Google Drive)

Client Desk can also run from the web address **https://indran-kunam.github.io/client-desk/** (GitHub Pages) and keep its data in **Google Drive › Client Desk › ClientDesk-data.json**. Then the phone (Chrome → Add to Home screen) and the computer (Edge → Apps → Install) use the same data. Every push to `main` updates the app on both.

One-time setup:
1. **GitHub Pages**: repository Settings → Pages → Source "Deploy from a branch", branch `main`, folder `/ (root)` → Save. (Free Pages needs a public repository; the code is public, client data never is.)
2. **Google Cloud** (signed in with the Google account that will hold the data): create a project "Client Desk" → APIs & Services → Library → enable **Google Drive API** → OAuth consent screen: External, name Client Desk, Testing, add your email as a test user → Credentials → Create credentials → OAuth client ID → Web application → Authorized JavaScript origins: `https://indran-kunam.github.io` → Create.
3. Put the Client ID in `app/config.js` (`googleClientId`). It is not a secret.

The app asks only for the `drive.file` permission: it can see files it created itself, nothing else in your Drive. Data is saved with a daily backup in `Client Desk/backups`. If two devices edit at once, the second save is refused and reloads the newest copy. Google sign-in lasts about an hour; after that the app shows "Reconnect Google Drive".

## Where the data is (folder on this computer)

Inside the folder you chose:

| File / folder | What it is |
|---|---|
| `ClientDesk-data.json` | All your clients and settings. This is the one file that matters. |
| `backups\ClientDesk-YYYY-MM-DD.json` | A copy made the first time you save each day. The last 60 are kept. |
| `exports\clients-YYYY-MM-DD.csv` | Created when you click **Settings → Export to CSV** (opens in Excel). |

**Restore a backup:** close Client Desk, copy a file from `backups`, paste it into the data folder and rename it to `ClientDesk-data.json`.

**Move to a new computer:** install Client Desk there, then copy the whole data folder across and choose it on first start.

### Keep it safe

The data file holds client personal information. Keep the data folder on a drive with **BitLocker** turned on (Settings → Privacy & security → Device encryption), or on your brokerage's secure storage. Don't put it in a public or shared folder, and don't commit it to GitHub (`.gitignore` already blocks the usual names).

## Using it

- **Load application**: pick a Velocity application PDF (exported, not scanned). The new-client form is filled in; fill the items listed in the red note (always commission; often lender type and lawyer), then **Save**.
- **+ Add client**: type a client in by hand.
- **Clients**: search by name, address, lender or phone (any format, e.g. `416-889-8944`). Clients who need a call are at the top.
- **Reminders**: renewal calls due in the next 90 days, and birthdays (including co-applicants) in the next 30 days.
- **Earnings**: commission + extra income by month (counted in the month the mortgage started), year to date, and by year.
- **Password**: under **Settings**, set a password to lock **Earnings** and each client's **Commission** tab. Only a salted PBKDF2-SHA256 fingerprint is stored in the data file, never the password. It locks on close, with **Lock**, or after 15 idle minutes. While locked, CSV export leaves out commission columns and editing a client keeps their commission unchanged. A forgotten password can't be recovered; removing the `pw` entry from `settings` in `ClientDesk-data.json` turns the lock off. Note: this hides commission in the app; the numbers themselves are still plain text inside the data file, so keep the folder on an encrypted drive.
- **Settings**: change the data folder, set the **current prime rate** (update it whenever banks change prime) and home-value growth, and import/export CSV.

Moving from the online Client Desk: there, open **Earnings → Backup → Download all clients**, then here use **Settings → Import from CSV**.

## How the numbers are worked out

- **Renewal call date** = maturity date minus 3 months. Alerts: *Call now* (date passed), *Call soon* (within 30 days), *OK*, *Done* (status Renewed or Lost).
- **Variable rate** = current prime + the client's spread.
- **Balances** use Canadian semi-annual compounding with regular payments and no prepayments; blank amortization means interest-only.
- **Current LTV** = (estimated balance today + prior mortgages) ÷ property value. **Future LTV** uses the balance at maturity and the property value grown at the yearly growth rate.

These are estimates. Check against the lender's statement before quoting a client.

## For future changes (developers / Claude)

- Everything is in `app/index.html` (HTML, CSS and JavaScript, no build step). Open it in Edge to test.
- Storage uses the browser's File System Access API: the chosen folder handle is remembered in IndexedDB; data is one JSON file (`{version, settings:{growth, prime}, clients:[…]}`), written whole on each save, with a daily backup first and a check that refuses to overwrite a file changed elsewhere.
- Client fields are defined once in the `FIELDS` list; the form, profile, CSV import and export all follow it. Add a field there to add it everywhere.
- The Velocity reader is `parseApp()`; PDFs are read with Mozilla pdf.js 3.11.174, bundled in `app/lib/` (Apache-2.0, see `app/lib/PDFJS-LICENSE.txt`).
- Launchers: `Client Desk.bat` and `Install-Shortcuts.ps1` open `app/index.html` with `msedge --app=…`.

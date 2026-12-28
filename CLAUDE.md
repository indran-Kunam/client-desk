# Client Desk — notes for Claude

Owner: Indran Kunaratnam, Ontario mortgage agent (Level 2, Lendsimpl). Plain-language answers, step-by-step Windows instructions; he is not a developer.

## What this is
An offline Windows mortgage-client CRM. One file does everything: `app/index.html` (HTML + CSS + JS, no build step, no framework). It runs in a Microsoft Edge app window (`msedge --app=file:///…/app/index.html`) via `Client Desk.bat` or the shortcuts made by `Install.bat` → `Install-Shortcuts.ps1`.

## Hard rules
- **Never put client data in this repo.** Data lives only in the folder the user picks (File System Access API). `.gitignore` blocks `ClientDesk-data.json`, `backups/`, `exports/`, `*.csv`, `*.pdf`. Never commit sample real client names, phones or amounts.
- Commission and earnings stay behind the password lock. The password is stored only as a PBKDF2-SHA256 hash (`settings.pw = {salt, iter, hash}`), never in plain text.
- Keep the UI compact (he asked for: slim 40px summary bar with no earnings in it, 238px client list, small profile header, tabs instead of scrolling).
- After a change: test in headless Chromium (override `window.showDirectoryPicker` to return `navigator.storage.getDirectory()` and serve `app/` on localhost), commit, push to `main`, and give him a fresh ZIP of the repo (excluding `.git`). Updating = extract over the same program folder, "Replace the files". Install.bat only needs re-running if the folder moves.

## Phone / web version
- Hosted on GitHub Pages at https://indran-kunam.github.io/client-desk/ (root `index.html` redirects to `app/`). PWA: `app/manifest.webmanifest`, `app/sw.js` (**bump `VERSION` in sw.js on every release** so devices update), icons `icon-192/512/maskable-512.png`.
- Storage is pluggable: `store` = `folderStore(dir)` (desktop File System Access) or `driveStore()` (Google Drive REST, scope `drive.file email`, Google Identity Services token client, client ID in `app/config.js`). Mode remembered in localStorage `cd-mode`. Drive files are tagged with `appProperties.clientdesk` = `root` (folder "Client Desk"), `data` (ClientDesk-data.json), `backups` (folder). Conflict check uses the Drive file `version`.
- Settings: "Move my data to Google Drive" (uploads current data unless Drive already has some), "Open a data file (.json)" (replace data after confirm).
- Test Drive mode in headless Chromium by mocking `google.accounts.oauth2` and routing `www.googleapis.com` to an in-memory fake; phone viewport 390x844. Use made-up names only; never commit test data.

## Map of app/index.html (search for these names)
- `FIELDS` — every client field `[group, key, label, type, options|'wide']`. Form, profile, CSV import/export all follow it. Groups: Client, Mortgage, `1st mortgage (for 2nd / 3rd position)`, Lawyer, Commission, Notes. `prior` is the 1st-mortgage balance (old CSV label "Prior mortgage balance ($)" still imports).
- Storage: `chooseFolder`, `reopenFolder`, `useDrive`, `loadData`, `saveData` (store.backup once a day, keep 60; conflict check via store stamp), `applyData`, `dataText`. Data file shape: `{version:1, settings:{growth, prime, pw}, clients:[…]}`.
- Maths: `calc(c)` → renewal call date (per client: `callDate` if set, else maturity − `callMonths`, default 3; same months for the 1st-mortgage call), alert (`matured` = past maturity and not Renewed/Lost/Contacted, `now`/`soon`/`called`/`ok`/`done`; status Contacted → `called`, Renewed/Lost → `done`), birthdays incl. co-applicant, balances with Canadian semi-annual compounding (`bal`), current/future LTV including the 1st mortgage, 1st-mortgage call date, `earned` = commission + extra. Variable rate = prime (Settings) + `spread` (`effRate`).
- Views: `stats` (bar: Call now, Calls due 30d, Birthdays 7d, Follow-ups due), `listHTML`, `profHTML` (tabs `ptab`: contact / mortgage / commission / lawyer), `formHTML`, `remindersView` (renewal calls ≤90 days incl. 1st mortgages; birthdays ≤30 days), `earningsView` (by start/closing month; only past start dates count as earned), `settingsView` (data folder, password, prime, growth, CSV).
- Password lock (Earnings, Settings, Commission tab): `pw`, `unlocked`, `locked()`, `pwHash`, `checkPw`, `makePw`, `lockHTML`, auto-lock after `LOCK_MIN` (15) idle minutes; locked edits keep commission; locked CSV export drops commission columns.
- Load application input: `pickApp` (showOpenFilePicker with id 'cdapps' so the computer remembers the last folder; phones use the hidden `#appFile` input) and window-wide drag & drop (`#dropHint` overlay, `okApp` = PDF/image) → `sendApp` feeds the file into `#appFile`'s change handler.
- Velocity application reader: `pdfText` (bundled pdf.js 3.11.174 in `app/lib/`, joins text items by x-gap) and `parseApp` (sections "Applicant Details:", "Subject Property:", "Mortgage Request:", "Existing Mortgages" for 2nd-position 1st mortgage; "Variable to Prime"; "Net Rate"). Tested on a real 1st-position Velocity app; the 2nd-mortgage "Existing Mortgages" parsing was only tested on a synthetic sample — ask for a real file if it misses.
- OCR: `docText` uses real PDF text when present, otherwise renders pages with pdf.js and runs bundled tesseract.js 5 (`lib/ocr/`, English, `ocrWorker`/`ocrCanvas`); also reads photos (image/*). `fixPostal` repairs O/0-type slips in Canadian postal codes. OCR needs the hosted (https/localhost) version; the old file:// shortcut can't start the OCR worker.
- Commitment letters: `READERS` list picks a reader by matching the PDF text; `parseEquitable` reads Equitable Bank commitment letters (section 'A. DETAILS OF MORTGAGE LOAN'); `parseCommunityTrust` reads Community Trust 'Standard Mortgage Commitment Letter' (usually scanned → OCR; MM/DD/YYYY dates; lender type defaults to B lender). `parseICSavings` reads IC Savings (Italian Canadian Savings & Credit Union) commitments; its READERS entry has `ocr:true`, which re-reads the PDF with our own OCR because their PDFs carry a garbled scanner text layer; uses `rowVal` for label rows with values on the next line; property value = loan ÷ LTV. Lender readers come before the Velocity reader in `READERS`. To add a lender: write `parseXxx(text)` returning the same fields as `parseApp`, add it to `READERS`, test on the real PDF locally (never commit it).
- Remote close (Drive mode): Settings → "Close Client Desk on my other devices" writes `settings.closeAt/closeBy` (device id in localStorage `cd-dev`); every device polls Drive every 45 s (`pollRemote`) and `closeHere()` wipes the screen and drops the Google token if `closeAt` is newer than its `openedAt`.
- Client list filters (`filt`): all, call (Calls due), bday (Birthdays 30 days), close (Upcoming closings = start date after today, soonest first), todo (Follow-ups, soonest first).
- Form dollar fields (label contains '($)') are text inputs with `data-money`; `commas()` formats while typing (Canadian 845,231 — he chose this over Indian 8,45,231); commas stripped on save.
- Deal follow-ups: `c.tasks=[{id,date,note,done,doneOn}]` (not in FIELDS, so not in CSV; form save copies `old.tasks`). Helpers `openT`, `tdays`, `ttag`. Shown in profile box above the tabs (`#tform` add, `data-tdone`/`data-tdel`), list filter `todo` (Follow-ups), stats bar 'Follow-ups due' (overdue + today; phone bar is 4 columns), Reminders card (overdue + next 30 days). No phone ringing — that needs Google Calendar (offered, not built).
- `Mark as called` button (`#called`) sets status Contacted + lastContact today.

## Related
- Online version (older, in Claude): artifact "Client desk" — no longer the main app.
- He asked: never open his data (Drive, computer folders, Gmail, artifacts) without asking first.
- Gmail indran@kulexlive.com is connected in Claude; birthday emails were discussed (button or morning Gmail drafts) but not built. Never send email without his OK.
- Open question from him: "earnings are wrong" — not yet pinned down (by closing month vs. paid date?).

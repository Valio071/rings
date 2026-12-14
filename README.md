# Rings — iPhone app

## 1. Build the .ipa (GitHub, free)
1. Sign in at github.com.
2. Click **+** → **New repository**. Name: `rings`. Choose **Public**. Create.
3. Click **uploading an existing file**.
4. Drag in everything from this folder: `App`, `Web`, `project.yml`, `README.md`.
5. Click **Commit changes**.
6. Open the **Actions** tab → **set up a workflow yourself**.
7. Delete the sample text. Paste the contents of `.github/workflows/build.yml`. Commit.
8. Actions tab → **Build iPhone app** → wait about 5 minutes for the green tick.
9. Open the run → **Artifacts** → download **Rings-ipa**. Unzip. You get `Rings.ipa`.

## 2. Install on iPhone (Windows PC, free Apple ID)
1. Install **iTunes** and **iCloud** from apple.com (not the Microsoft Store versions).
2. Install **Sideloadly** from sideloadly.io.
3. Connect the iPhone by cable. Tap **Trust** on the phone.
4. Open Sideloadly. Drag in `Rings.ipa`. Enter your Apple ID. Click **Start**.
5. iPhone: Settings → General → VPN & Device Management → your Apple ID → **Trust**.
6. iPhone: Settings → Privacy & Security → **Developer Mode** → On. Restart when asked.
7. Open **Rings**.

## 3. Keep it running
- Free Apple ID signatures last 7 days.
- In Sideloadly, enable **automatic refresh**. Keep the PC on and on the same Wi-Fi.
- Or reconnect and click Start again within 7 days. Your data stays.

## Notes
- Data is stored on the phone. It does not sync with the Claude version.
- Works offline. Fonts load when online; offline it uses system fonts.
- To update the app: replace `Web/index.html` in the repo. GitHub rebuilds it.

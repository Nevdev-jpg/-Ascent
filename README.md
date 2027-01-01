# Ascent Community 1.0.15

Plan a course of study, track weekly tasks and take notes on Android and Windows. Start offline with your own topics, import a plan or sign in to sync across devices and use the AI planner.

## Install Build 15

[Get the Community installers on GitHub Releases](https://github.com/Nevdev-jpg/-Ascent/releases/tag/v1.0.15)

Export a backup first and wait for **Synced** if you use a cloud account.

- **Android 8+** — Ascent.apk installs as **Ascent 15 · Team** alongside Build 14. It uses a separate package and signing key. Sign in to the same account or restore an offline backup. Keep the old app until you verify your data. This test APK does not receive automatic GitHub updates.
- **Windows x64** — Close Ascent Community, then run Ascent-Setup.exe. The app checks GitHub on launch and every six hours. You choose when to install updates.

## What changed

- Ascent can merge independent changes across devices. If edits overlap, review the two copies in Settings → Cloud & sign-in → Resolve conflict.
- Rename or delete saved plans, edit suggested titles and open direct course references where available.
- Search weekly notes, expand the editor, insert a template and tick checklist items in Preview.
- See daily progress, the next task and remaining AI attempts when the server supports usage reporting.

## Cloud setup

For a fresh deployment, the included SQL sets a default of five attempts per account per UTC day. An administrator can set an account-specific cap in ascent_ai_limits. The usage counter reads only the signed-in user's allowance. Existing deployments should keep their own quota policy and match the ascent_my_usage function to it. Do not rerun the full installation script on a live project.

## Build

- Desktop uses Electron 39.2.7. Run Electron against desktop/ for development. For packaging, extract the x64 Windows Electron distribution to winshare, rename electron.exe to Ascent.exe, remove default_app.asar, and copy desktop/ as winshare/resources/app/. Adjust the output path in winshare.nsi and run makensis. Regenerate the uninstall file list when changing the runtime.
- Android scripts use Bash, Java, Python and Android SDK tools. Set SDK_ROOT with android-35/android.jar and build tools in android-15/ as referenced by the scripts. From android/ run bash compile.sh and bash package.sh. For subsequent releases restore your own keystore and pass file before packaging. Never commit them.
- For an independent deployment use your own Supabase URL and publishable key in desktop/index.html and update the host allowlist in MainActivity.java. Run supabase/Ascent-Install.sql on a fresh project, deploy ascent-delete and ascent-plan, and configure the provider secrets on the server only. Use email templates with one-time codes. Never put privileged keys in the client.

## Privacy

Signed-in profiles sync through Supabase. An online plan sends your goal and study preferences to the configured AI provider. Avoid personal or confidential information in goals. Check learning recommendations before relying on them. GitHub receives Windows release checks. Offline study and local backups are available without an account.

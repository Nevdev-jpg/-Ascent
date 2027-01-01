# Ascent Community 1.0.16

Plan a course of study, track weekly tasks and take notes on Android and Windows. Start offline with your own topics, import a plan or sign in to sync across devices and use the AI planner.

## Install Build 16

[Download the latest Community release](https://github.com/Nevdev-jpg/-Ascent/releases/latest)

Export a backup first and wait for **Synced** if you use a cloud account.

- **Android 8+** — Open Ascent.apk and tap Update over Build 15 Team. Build 15 requires this one manual download. Build 14 uses a different package. Keep that copy until you have verified your account or restored your offline backup.
- **Windows x64** — Close Ascent Community and run Ascent-Setup.exe.

## Updates

Ascent checks the latest stable GitHub release on launch and about every six hours while open, including when the app returns to the foreground after that interval. Choose Download to open the matching installer in your browser, or Later to dismiss the notice for this session. Settings → Check for updates lets you check at any time. You approve installation on your device.

For future releases, keep the package and signing identity, increase the Android version code and update installed16, the desktop package, Android manifest, UI and NSIS version. Publish a stable vX.Y.Z tag with Ascent.apk and Ascent-Setup.exe. Never upload signing keys or passwords.

## Cloud setup

For a fresh deployment, the included SQL sets a default of five attempts per account per UTC day. An administrator can set an account-specific cap in ascent_ai_limits. The usage counter reads only the signed-in user's allowance. Existing deployments should keep their own quota policy and match the ascent_my_usage function to it. Do not rerun the full installation script on a live project.

## Build

- Desktop uses Electron 39.2.7. Run Electron against desktop/ for development. For packaging, extract the x64 Windows Electron distribution to winshare, rename electron.exe to Ascent.exe, remove default_app.asar, and copy desktop/ as winshare/resources/app/. Adjust the output path in winshare.nsi and run makensis. Regenerate the uninstall file list when changing the runtime.
- Android scripts use Bash, Java, Python and Android SDK tools. Set SDK_ROOT with android-35/android.jar and build tools in android-15/ as referenced by the scripts. From android/ run bash compile.sh and bash package.sh. For subsequent releases restore your own keystore and pass file before packaging. Never commit them.
- For an independent deployment use your own Supabase URL and publishable key in desktop/index.html and update the host allowlist in MainActivity.java. Run supabase/Ascent-Install.sql on a fresh project, deploy ascent-delete and ascent-plan, and configure the provider secrets on the server only. Use email templates with one-time codes. Never put privileged keys in the client.

## Privacy

Signed-in profiles sync through Supabase. An online plan sends your goal and study preferences to the configured AI provider. Avoid personal or confidential information in goals. Check learning recommendations before relying on them. GitHub receives release checks. Offline study and local backups are available without an account.


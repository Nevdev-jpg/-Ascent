# Ascent Community · 1.0.14

A personal learning workspace for Android and Windows. Start offline with a goal and weekly topics, import a plan, or sign in to use cloud sync and the AI planner. Each new profile starts without a preloaded personal roadmap or document library.

## Install

Use the latest stable release. Choose Ascent.apk for Android 8+ or Ascent-Setup.exe for Windows x64. Back up your workspace before updating. Close the Windows app before running its installer.

## Updates

The app checks Nevdev-jpg/-Ascent on GitHub at launch and every six hours. Publish stable releases tagged v1.0.15 and higher with those same asset names. Update checkBuild in desktop/index.html, the desktop package, NSIS and the Android manifest for each new build. Increment versionCode. Keep the signing key and pass file private and backed up. Users choose when to download and install.

## Build

- Desktop uses Electron 39.2.7. Run Electron against desktop/ for development. For packaging, extract the x64 Windows Electron distribution to winshare, rename electron.exe to Ascent.exe, remove default_app.asar, and copy desktop/ as winshare/resources/app/. Adjust the output path in winshare.nsi and run makensis. Regenerate the uninstall file list when changing the runtime.
- Android scripts use Bash, Java, Python and Android SDK tools. Set SDK_ROOT with android-35/android.jar and build tools in android-15/ as referenced by the scripts. From android/ run bash compile.sh and bash package.sh. For subsequent releases restore your own keystore and pass file before packaging. Never commit them.
- For an independent deployment use your own Supabase URL and publishable key in desktop/index.html and update the host allowlist in MainActivity.java. Run supabase/Ascent-Install.sql on a fresh project, deploy ascent-delete and ascent-plan, and configure the provider secrets on the server only. Use email templates with one-time codes. Never put privileged keys in the client.

## Privacy

Signed-in profiles sync through Supabase. An online plan sends your goal and study preferences to the configured AI provider. Avoid personal or confidential information in goals. Check learning recommendations before relying on them. GitHub receives release checks. Offline study and local backups are available without an account.

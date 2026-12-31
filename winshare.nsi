Unicode True
Name "Ascent Community 1.0 Build 11"
OutFile "/mnt/data/Ascent-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Ascent Community"
RequestExecutionLevel user
Icon "winshare\resources\app\Ascent.ico"
SetCompressor zlib
Page instfiles
Section
SetOutPath "$INSTDIR"
File /r "winshare\*"
CreateShortcut "$DESKTOP\Ascent Community.lnk" "$INSTDIR\Ascent.exe" "" "$INSTDIR\resources\app\Ascent.ico"
CreateShortcut "$SMPROGRAMS\Ascent Community.lnk" "$INSTDIR\Ascent.exe" "" "$INSTDIR\resources\app\Ascent.ico"
WriteUninstaller "$INSTDIR\Uninstall.exe"
!define K "Software\Microsoft\Windows\CurrentVersion\Uninstall\Ascent Community"
WriteRegStr HKCU "${K}" "DisplayName" "Ascent Community"
WriteRegStr HKCU "${K}" "DisplayVersion" "1.0.11"
WriteRegStr HKCU "${K}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd
Section "Uninstall"
!include "remove.nsh"
Delete "$DESKTOP\Ascent Community.lnk"
Delete "$SMPROGRAMS\Ascent Community.lnk"
Delete "$INSTDIR\Uninstall.exe"
RMDir "$INSTDIR\resources\app"
RMDir "$INSTDIR\resources"
RMDir "$INSTDIR\locales"
RMDir "$INSTDIR"
DeleteRegKey HKCU "${K}"
SectionEnd

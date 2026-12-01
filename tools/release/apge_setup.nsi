; APGE – instalátor (ADR-306). Instalace pro aktuálního uživatele (bez admin práv), aby šly aktualizace
; vyměnit přímo z enginu: %LOCALAPPDATA%\Programs\APGE. Obsahuje jen engine (APGE.exe + verze), žádné projekty.
; Sestavení: makensis -DVERSION=2026.12.1 -DSRC=<složka s APGE.exe> apge_setup.nsi
Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
!include "MUI2.nsh"

!ifndef VERSION
  !define VERSION "dev"
!endif
!ifndef SRC
  !define SRC "."
!endif
!define APP "APGE"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\APGE"

Name "APGE ${VERSION}"
OutFile "APGE-Setup-${VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\APGE"
InstallDirRegKey HKCU "Software\APGE" "InstallDir"
BrandingText "APGE – Arnie Production Game Engine"
VIProductVersion "0.0.0.0"
VIAddVersionKey "ProductName" "APGE"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "APGE Setup"
VIAddVersionKey "FileVersion" "${VERSION}"

!define MUI_ICON "apge_icon.ico"
!define MUI_UNICON "apge_icon.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\APGE.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Start APGE"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Czech"

Section "APGE" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${SRC}\APGE.exe"
  File "${SRC}\apge_version.txt"
  File "apge_icon.ico"
  Delete "$INSTDIR\APGE.exe.old"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$DESKTOP\APGE.lnk" "$INSTDIR\APGE.exe" "" "$INSTDIR\APGE.exe" 0
  CreateDirectory "$SMPROGRAMS\APGE"
  CreateShortcut "$SMPROGRAMS\APGE\APGE.lnk" "$INSTDIR\APGE.exe" "" "$INSTDIR\APGE.exe" 0
  CreateShortcut "$SMPROGRAMS\APGE\Uninstall APGE.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\APGE" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayName" "APGE"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINST_KEY}" "Publisher" "Arnie Production"
  WriteRegStr HKCU "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\APGE.exe"
  WriteRegStr HKCU "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINST_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINST_KEY}" "URLUpdateInfo" "https://github.com/eda9777cz-gif/apge/releases"
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINST_KEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\APGE.exe"
  Delete "$INSTDIR\APGE.exe.old"
  Delete "$INSTDIR\APGE.exe.new"
  Delete "$INSTDIR\apge_version.txt"
  Delete "$INSTDIR\apge_icon.ico"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\APGE.lnk"
  Delete "$SMPROGRAMS\APGE\APGE.lnk"
  Delete "$SMPROGRAMS\APGE\Uninstall APGE.lnk"
  RMDir "$SMPROGRAMS\APGE"
  DeleteRegKey HKCU "${UNINST_KEY}"
  DeleteRegKey HKCU "Software\APGE"
  ; projekty a nastavení uživatele (Dokumenty, %APPDATA%\APGE) zůstávají
SectionEnd

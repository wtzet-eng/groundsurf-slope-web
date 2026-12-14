Unicode true
!include "MUI2.nsh"
Name "GroundSurf Slope Stability S0.5.6"
OutFile "../../downloads/GroundSurf-Slope-S056-Windows-Setup.exe"
InstallDir "$LOCALAPPDATA\GroundSurf\Slope Stability"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "0.5.6.0"
VIAddVersionKey "ProductName" "GroundSurf Slope Stability"
VIAddVersionKey "FileDescription" "GroundSurf Slope Stability offline research preview installer"
VIAddVersionKey "FileVersion" "0.5.6"
VIAddVersionKey "ProductVersion" "0.5.6"
VIAddVersionKey "CompanyName" "GroundSurf"
VIAddVersionKey "LegalCopyright" "GroundSurf"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Install the offline GroundSurf Slope Stability research and educational preview. It uses your installed modern browser. No internet connection or administrator rights are needed. This is not qualified engineering design software."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Section "GroundSurf Slope Stability (required)" Core
  SectionIn RO
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File "../../GroundSurf-Slope-S056.html"
  File "../../Selborne-teaching-section.json"
  File "../../GroundSurf-Selborne-Tutorial-Notes.md"
  File "../../verification.md"
  File "README.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\GroundSurf Slope Stability"
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability\GroundSurf Slope Stability.lnk" "$WINDIR\explorer.exe" '$\"$INSTDIR\GroundSurf-Slope-S056.html$\"'
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability\Tutorial files.lnk" "$WINDIR\explorer.exe" '$\"$INSTDIR$\"'
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability\Uninstall.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "DisplayName" "GroundSurf Slope Stability S0.5.6"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "DisplayVersion" "0.5.6"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "Publisher" "GroundSurf"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability" "NoRepair" 1
SectionEnd

Section /o "Desktop shortcut" DesktopShortcut
  SetShellVarContext current
  CreateShortCut "$DESKTOP\GroundSurf Slope Stability.lnk" "$WINDIR\explorer.exe" '$\"$INSTDIR\GroundSurf-Slope-S056.html$\"'
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\GroundSurf Slope Stability.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability\GroundSurf Slope Stability.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability\Tutorial files.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability\Uninstall.lnk"
  RMDir "$SMPROGRAMS\GroundSurf Slope Stability"
  Delete "$INSTDIR\GroundSurf-Slope-S056.html"
  Delete "$INSTDIR\Selborne-teaching-section.json"
  Delete "$INSTDIR\GroundSurf-Selborne-Tutorial-Notes.md"
  Delete "$INSTDIR\verification.md"
  Delete "$INSTDIR\README.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeStability"
SectionEnd

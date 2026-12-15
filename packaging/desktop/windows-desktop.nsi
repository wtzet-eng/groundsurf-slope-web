Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
Name "GroundSurf Slope Stability Desktop S0.5.6"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\GroundSurf\Slope Stability Desktop"
RequestExecutionLevel user
SetCompressor /SOLID lzma
VIProductVersion "0.5.6.0"
VIAddVersionKey "ProductName" "GroundSurf Slope Stability Desktop"
VIAddVersionKey "FileDescription" "GroundSurf offline standalone desktop installer"
VIAddVersionKey "FileVersion" "0.5.6"
VIAddVersionKey "ProductVersion" "0.5.6"
VIAddVersionKey "CompanyName" "GroundSurf"
VIAddVersionKey "LegalCopyright" "GroundSurf"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Install the standalone GroundSurf Slope Stability research preview with its own desktop window and bundled runtime. No external browser or administrator rights are needed. This is not qualified engineering design software."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "This installer requires 64-bit Windows on an x64-compatible system."
    Abort
  ${EndIf}
  IfFileExists "$INSTDIR\*.*" 0 done
  IfFileExists "$INSTDIR\GroundSurf-Desktop.marker" done
    MessageBox MB_ICONSTOP "The target directory already exists and is not a recognised GroundSurf Desktop installation."
    Abort
  done:
FunctionEnd

Section "GroundSurf Slope Stability Desktop (required)" Core
  SectionIn RO
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  SetOverwrite on
  File /r "${STAGE}\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\GroundSurf Slope Stability Desktop"
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability Desktop\GroundSurf Slope Stability Desktop.lnk" "$INSTDIR\GroundSurf-Slope.exe"
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability Desktop\Tutorial files.lnk" "$WINDIR\explorer.exe" '$\"$INSTDIR\resources\app$\"'
  CreateShortCut "$SMPROGRAMS\GroundSurf Slope Stability Desktop\Uninstall.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "DisplayName" "GroundSurf Slope Stability Desktop S0.5.6"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "DisplayVersion" "0.5.6"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "Publisher" "GroundSurf"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop" "NoRepair" 1
SectionEnd

Section /o "Desktop shortcut" DesktopShortcut
  SetShellVarContext current
  CreateShortCut "$DESKTOP\GroundSurf Slope Stability Desktop.lnk" "$INSTDIR\GroundSurf-Slope.exe"
SectionEnd

Section "Uninstall"
  SetShellVarContext current
  Delete "$DESKTOP\GroundSurf Slope Stability Desktop.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability Desktop\GroundSurf Slope Stability Desktop.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability Desktop\Tutorial files.lnk"
  Delete "$SMPROGRAMS\GroundSurf Slope Stability Desktop\Uninstall.lnk"
  RMDir "$SMPROGRAMS\GroundSurf Slope Stability Desktop"
  !include "${UNINSTALL_LIST}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\GroundSurfSlopeDesktop"
SectionEnd

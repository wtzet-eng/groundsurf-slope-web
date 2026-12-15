param(
  [Parameter(Mandatory=$true)][string]$Source,
  [Parameter(Mandatory=$true)][string]$Output,
  [Parameter(Mandatory=$true)][string]$IdentityName,
  [Parameter(Mandatory=$true)][string]$Publisher,
  [Parameter(Mandatory=$true)][string]$PublisherDisplayName
)
$ErrorActionPreference = 'Stop'
if ($IdentityName -notmatch '^[A-Za-z0-9.-]{3,50}$') { throw 'Invalid package identity name' }
if (!(Test-Path (Join-Path $Source 'GroundSurf-GPR.exe'))) { throw 'Missing original GPR executable' }
$stage = Join-Path (Split-Path -Parent $Output) 'msix-stage'
if (Test-Path $stage) { throw 'Use an empty staging directory' }
New-Item -ItemType Directory -Path $stage | Out-Null
# The Store owns installation and removal. Do not include an NSIS uninstaller.
Get-ChildItem -LiteralPath $Source -Force | Where-Object { $_.Name -ne 'Uninstall.exe' } | Copy-Item -Destination $stage -Recurse -Force
$assets = Join-Path $stage 'StoreAssets'
New-Item -ItemType Directory -Path $assets | Out-Null
Add-Type -AssemblyName System.Drawing
# Internal pilot artwork only; replace with approved GroundSurf branding before submission.
foreach ($size in @(44,50,150)) {
  $bmp = [System.Drawing.Bitmap]::new($size,$size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::FromArgb(33,33,33))
  $font = [System.Drawing.Font]::new('Arial',[float]($size*0.30),[System.Drawing.FontStyle]::Bold,[System.Drawing.GraphicsUnit]::Pixel)
  $format = [System.Drawing.StringFormat]::new()
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $format.LineAlignment = [System.Drawing.StringAlignment]::Center
  $rect = [System.Drawing.RectangleF]::new(0,0,$size,$size)
  $g.DrawString('GS',$font,[System.Drawing.Brushes]::White,$rect,$format)
  $bmp.Save((Join-Path $assets "Logo$size.png"),[System.Drawing.Imaging.ImageFormat]::Png)
  $format.Dispose(); $font.Dispose(); $g.Dispose(); $bmp.Dispose()
}
$n = [Security.SecurityElement]::Escape($IdentityName)
$p = [Security.SecurityElement]::Escape($Publisher)
$d = [Security.SecurityElement]::Escape($PublisherDisplayName)
@"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10" xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10" xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities" IgnorableNamespaces="uap rescap">
  <Identity Name="$n" Publisher="$p" Version="1.0.2.0" ProcessorArchitecture="x64"/>
  <Properties>
    <DisplayName>GroundSurf GPR</DisplayName>
    <PublisherDisplayName>$d</PublisherDisplayName>
    <Logo>StoreAssets\Logo50.png</Logo>
  </Properties>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.19041.0" MaxVersionTested="10.0.26100.0"/>
  </Dependencies>
  <Resources><Resource Language="en-us"/></Resources>
  <Applications>
    <Application Id="GroundSurfGPR" Executable="GroundSurf-GPR.exe" EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="GroundSurf GPR" Description="Ground-penetrating radar processing and interpretation." BackgroundColor="#212121" Square150x150Logo="StoreAssets\Logo150.png" Square44x44Logo="StoreAssets\Logo44.png"/>
    </Application>
  </Applications>
  <Capabilities><rescap:Capability Name="runFullTrust"/></Capabilities>
</Package>
"@ | Set-Content -LiteralPath (Join-Path $stage 'AppxManifest.xml') -Encoding utf8
$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin" -Directory | Where-Object { $_.Name -match '^10\.0\.\d+\.0$' -and (Test-Path (Join-Path $_.FullName 'x64\makeappx.exe')) } | Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
if (!$sdk) { throw 'Windows SDK MakeAppx not found' }
$makeappx = Join-Path $sdk.FullName 'x64\makeappx.exe'
& $makeappx pack /d $stage /p $Output /o
if ($LASTEXITCODE -ne 0) { throw 'MSIX packing failed' }
$verify = Join-Path (Split-Path -Parent $Output) 'msix-unpacked'
& $makeappx unpack /p $Output /d $verify /o
if ($LASTEXITCODE -ne 0) { throw 'MSIX unpack validation failed' }
# Confirm every original application file survived packing byte for byte.
Get-ChildItem -LiteralPath $Source -Recurse -File -Force | ForEach-Object {
  $rel = [IO.Path]::GetRelativePath($Source,$_.FullName)
  if ($rel -ne 'Uninstall.exe') {
    $target = Join-Path $verify $rel
    if (!(Test-Path -LiteralPath $target) -or (Get-FileHash -LiteralPath $_.FullName).Hash -ne (Get-FileHash -LiteralPath $target).Hash) { throw "Payload mismatch: $rel" }
  }
}
Get-FileHash -LiteralPath $Output -Algorithm SHA256
Write-Host 'PASS MSIX structural validation and byte-for-byte scientific payload preservation'

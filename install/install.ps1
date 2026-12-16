# BRIK64 CLI installer (Windows PowerShell).
# Downloads the release archive from GitHub Releases, verifies SHA-256 against
# SHA256SUMS.txt, and installs it under $env:LOCALAPPDATA\brik64 with a brik64.cmd launcher.
#
# Env: BRIK64_VERSION (default 0.1.9), BRIK64_BASE_URL (default GitHub Releases download base)
$ErrorActionPreference = 'Stop'

$Version = if ($env:BRIK64_VERSION) { $env:BRIK64_VERSION } else { '0.1.9' }
if ($env:BRIK64_VERSION -and ($env:BRIK64_VERSION -ne '0.1.9')) {
  $WarningText = "brik64 install: WARNING: BRIK64_VERSION=$($env:BRIK64_VERSION) overrides the default 0.1.9. Run 'Remove-Item Env:BRIK64_VERSION' to install the latest release."
  try {
    if ([version]$env:BRIK64_VERSION -lt [version]'0.1.9') {
      $WarningText += ' (older than the latest release)'
    }
  } catch {
    # Keep the plain warning when the value is not a dotted numeric version.
  }
  Write-Warning $WarningText
}
$BaseUrl = if ($env:BRIK64_BASE_URL) { $env:BRIK64_BASE_URL } else { "https://github.com/brik64/brik64/releases/download" }
$Tag = "v$Version"
$ReleaseTag = if ($Version -eq '0.1.6') { 'v0.1.6%2Bdocs.1' } else { $Tag }
$Archive = "brik64-cli-$Tag-windows-x64.zip"
$Prefix = Join-Path $env:LOCALAPPDATA 'brik64'

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Node.js 24 or newer is required.' }
if ([int](node -p 'process.versions.node.split(".")[0]') -lt 24) { throw 'Node.js 24 or newer is required.' }

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ("brik64-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $Tmp | Out-Null
try {
  Invoke-WebRequest -UseBasicParsing "$BaseUrl/$ReleaseTag/$Archive" -OutFile (Join-Path $Tmp $Archive)
  Invoke-WebRequest -UseBasicParsing "$BaseUrl/$ReleaseTag/SHA256SUMS.txt" -OutFile (Join-Path $Tmp 'SHA256SUMS.txt')

  $line = Get-Content (Join-Path $Tmp 'SHA256SUMS.txt') | Where-Object { $_ -match [regex]::Escape($Archive) } | Select-Object -First 1
  if (-not $line) { throw "$Archive is not listed in SHA256SUMS.txt." }
  $expected = ($line -split '\s+')[0].ToLower()
  $actual = (Get-FileHash (Join-Path $Tmp $Archive) -Algorithm SHA256).Hash.ToLower()
  if ($expected -ne $actual) { throw "SHA-256 mismatch for $Archive. Aborting." }
  Write-Output "SHA-256 verified: $actual"

  Expand-Archive -Path (Join-Path $Tmp $Archive) -DestinationPath $Tmp -Force
  $Package = Join-Path $Tmp "brik64-cli-$Tag-windows-x64"
  if ($Version -in @('0.1.9', '0.1.8', '0.1.7', '0.1.6')) {
    $Readme = Get-Content -Raw -LiteralPath (Join-Path $Package 'README.md')
    $VersionField = '- Package version: `{0}`' -f $Version
    $KeyField = '- Built-in key id: `public-v{0}`' -f $Version.Replace('.', '')
    foreach ($Field in @($VersionField, $KeyField, '- Telemetry: off by default.')) {
      if (-not $Readme -or -not $Readme.Contains($Field)) { throw 'Missing or inconsistent release README.' }
    }
  }
  $Dest = Join-Path $Prefix $Tag
  if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
  New-Item -ItemType Directory -Path $Dest -Force | Out-Null
  Copy-Item -Recurse -Force (Join-Path $Package '*') $Dest

  $Launcher = Join-Path $Prefix 'brik64.cmd'
  Set-Content -Path $Launcher -Value "@echo off`r`nnode `"$Dest\bin\brik64.cjs`" %*"
  Write-Output "Installed brik64 $Version to $Dest. Add $Prefix to your PATH, then run: brik64 --version"
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

# BRIK64 CLI installer (Windows PowerShell).
# Downloads the release archive from GitHub Releases, verifies SHA-256 against
# SHA256SUMS.txt, and installs it under $env:LOCALAPPDATA\brik64 with a brik64.cmd launcher.
#
# Env: BRIK64_VERSION (default 0.2.0), BRIK64_BASE_URL (default GitHub Releases download base)
$ErrorActionPreference = 'Stop'

$Version = if ($env:BRIK64_VERSION) { $env:BRIK64_VERSION } else { '0.2.0' }
if ($env:BRIK64_VERSION -and ($env:BRIK64_VERSION -ne '0.2.0')) {
  $WarningText = "brik64 install: WARNING: BRIK64_VERSION=$($env:BRIK64_VERSION) overrides the default 0.2.0. Run 'Remove-Item Env:BRIK64_VERSION' to install the latest release."
  try {
    if ([version]$env:BRIK64_VERSION -lt [version]'0.2.0') {
      $WarningText += ' (older than the latest release)'
    }
  } catch {
    # Keep the plain warning when the value is not a dotted numeric version.
  }
  Write-Warning $WarningText
}
if ($Version -cnotin @('0.2.0','0.1.9')) { throw 'Outside reviewed release set' }
$BaseUrl = if ($env:BRIK64_BASE_URL) { $env:BRIK64_BASE_URL } else { "https://github.com/brik64/brik64/releases/download" }
if ($Version -cnotmatch '\A[0-9]+\.[0-9]+\.[0-9]+(?:[-+][A-Za-z0-9._+-]+)?\z') { throw 'Invalid version' }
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

  $Pattern = "\A[0-9a-fA-F]{64}\s+\*?" + [regex]::Escape($Archive) + "\z"
  $Lines = @(Get-Content -LiteralPath (Join-Path $Tmp 'SHA256SUMS.txt') | Where-Object { $_ -cmatch $Pattern })
  if ($Lines.Count -ne 1) { throw 'Missing or duplicate archive checksum.' }
  $line = $Lines[0]
  $expected = ($line -split '\s+')[0].ToLower()
  $actual = (Get-FileHash (Join-Path $Tmp $Archive) -Algorithm SHA256).Hash.ToLower()
  if ($expected -ne $actual) { throw "SHA-256 mismatch for $Archive. Aborting." }
  Write-Output "SHA-256 verified: $actual"

  $Reviewed = @{
    'brik64-cli-v0.1.9-windows-x64.zip' = '7d5a858d9ad4c5ce286e2be080a10892f138a461701ba9a8755f1b8ce66c8e5e'
    'brik64-cli-v0.2.0-windows-x64.zip' = '4dfc4b80ad8bd97a6423325bd5ae630f996e58e8ccbd2038f62c53e47105469f'
  }
  if (-not $Reviewed.ContainsKey($Archive) -or $actual -cne $Reviewed[$Archive]) { throw 'Unreviewed release archive' }
  Expand-Archive -Path (Join-Path $Tmp $Archive) -DestinationPath $Tmp -Force
  $Package = Join-Path $Tmp "brik64-cli-$Tag-windows-x64"
  if ($Version -eq '0.2.0') {
    $Policy = @'
const fs = require("node:fs");
const path = require("node:path");
const [root, version] = process.argv.slice(2);
function read(name) {
  const file = path.join(root, name);
  if (!fs.lstatSync(file).isFile()) throw Error("Invalid release file");
  return fs.readFileSync(file, "utf8");
}
const pkg = JSON.parse(read("package.json"));
const lines = read("README.md").split(/\r?\n/);
const start = "<!-- BRIK64 release policy: generated -->";
const end = "<!-- end BRIK64 release policy -->";
const tick = String.fromCharCode(96);
const fields = [
  "- Package version: " + tick + version + tick,
  "- Built-in key id: " + tick + "public-v" + version.replaceAll(".", "") + tick + " in official release bundles only.",
  "- Telemetry: off by default. Run " + tick + "brik64 telemetry on" + tick + " to enable optional usage events."
];
const block = [start, "", ...fields, "", end];
const offset = lines.indexOf(start);
if (pkg.name !== "@brik64/cli" || pkg.version !== version ||
    offset < 0 || !block.every((s,i) => lines[offset+i] === s) ||
    lines.filter(s => s === start || s === end).length !== 2 ||
    lines.filter(s => /^\s*-\s*(Package version|Built-in key id|Telemetry(?: policy)?)\s*:/i.test(s)).length !== 3)
  throw Error("Missing or inconsistent release README.");
'@
    $Policy | & node - $Package $Version
    if ($LASTEXITCODE -ne 0) { throw 'Release policy validation failed.' }
  }
  if ($Version -in @('0.1.9', '0.1.8', '0.1.7', '0.1.6')) {
    $Readme = Get-Content -Raw -LiteralPath (Join-Path $Package 'README.md')
    $VersionField = '- Package version: `{0}`' -f $Version
    $KeyField = '- Built-in key id: `public-v{0}`' -f $Version.Replace('.', '')
    foreach ($Field in @($VersionField, $KeyField, '- Telemetry: off by default.')) {
      if (-not $Readme -or -not $Readme.Contains($Field)) { throw 'Missing or inconsistent release README.' }
    }
  }
  $Activation = @'
// Embedded into install.ps1 at build time. ASCII only for Windows PowerShell.
'use strict'
const fs=require('node:fs')
const path=require('node:path')
const {createHash}=require('node:crypto')
const [source,prefix,version,tmp]=process.argv.slice(2)
if(!/^\d+\.\d+\.\d+(?:[-+][A-Za-z0-9._+-]+)?$/.test(version)) throw Error('Invalid release version')
const tag='v'+version
const stat=p=>fs.lstatSync(p,{throwIfNoEntry:false})
function inventory(dir){
  const files=[]
  function visit(base){
    const folder=path.join(dir,base)
    if(!fs.lstatSync(folder).isDirectory()) throw Error('Invalid directory')
    for(const name of fs.readdirSync(folder).sort()){
      if(!/^[A-Za-z0-9._-]+$/.test(name)||name.endsWith('.')) throw Error('Invalid package path')
      const key=base?base+'/'+name:name
      const file=path.join(dir,key),s=stat(file)
      if(s.isDirectory())visit(key)
      else if(s.isFile()&&s.nlink===1) files.push([key,createHash('sha256').update(fs.readFileSync(file)).digest('hex')])
      else throw Error('Invalid package entry')
    }
  }
  visit('')
  if(!files.some(([k])=>k==='bin/brik64.cjs'))throw Error('Missing CLI')
  return createHash('sha256').update(JSON.stringify(files)).digest('hex')
}
const id=inventory(source)
if(version==='0.2.0'&&id!=='229e7d337d4f54109c547e88e8328cc40ffb2daab4a0fb3d9bce64dfd854a364') throw Error('Unreviewed release tree')
fs.mkdirSync(prefix,{recursive:true})
if(!stat(prefix).isDirectory())throw Error('Invalid prefix')
const pending=fs.mkdtempSync(path.join(prefix,'.install-'))
try{
  const stage=path.join(pending,'package')
  fs.cpSync(source,stage,{recursive:true,errorOnExist:true,force:false})
  if(inventory(stage)!==id)throw Error('Copy mismatch')
  if(version==='0.2.0'){
    const exe=path.join(stage,'bin','brik64.cjs')
    function check(exe,version,home){
const fs = require('node:fs')
const {execFileSync} = require('node:child_process')
const stat = fs.lstatSync(exe)
if (!stat.isFile() || stat.nlink !== 1) throw Error('Invalid CLI entry')
const info = JSON.parse(execFileSync(process.execPath, [exe,'version','--json'], {
  encoding:'utf8', timeout:15000, maxBuffer:65536,
  cwd:require('node:path').dirname(exe),
  env:{HOME:home,PATH:process.env.PATH}
}))
if (info?.name !== '@brik64/cli' || info.version !== version ||
    info.engine?.key_source !== 'builtin' || info.engine.key_configured !== true ||
    info.engine.builtin_key !== 'public-v'+version.replaceAll('.',''))
  throw Error('Inconsistent CLI release metadata')
    }
    check(exe,version,tmp)
    if(inventory(stage)!==id)throw Error('Runtime changed package')
  }
  let name=tag
  if(stat(path.join(prefix,name))&&inventory(path.join(prefix,name))!==id) name+='-'+id
  const dest=path.join(prefix,name)
  if(!stat(dest))fs.renameSync(stage,dest)
  else if(inventory(dest)!==id)throw Error('Conflicting destination')
  const launcher=path.join(prefix,'brik64.cmd')
  const old=stat(launcher)
  if(old&&(!old.isFile()||old.nlink!==1))throw Error('Invalid launcher')
  const next=path.join(pending,'brik64.cmd')
  fs.writeFileSync(next,'@echo off\r\nsetlocal DisableDelayedExpansion\r\nnode "%~dp0'+name+'\\bin\\brik64.cjs" %*\r\n',{flag:'wx'})
  fs.renameSync(next,launcher)
  console.log('Installed brik64 '+version+' to '+dest)
}finally{
  fs.rmSync(pending,{recursive:true,force:true})
}

'@
  $Activation | & node - $Package $Prefix $Version $Tmp
  if ($LASTEXITCODE -ne 0) { throw 'Activation failed.' }
  Write-Output "Add $Prefix to your PATH, then run: brik64 --version"
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

#!/usr/bin/env bash
# BRIK64 CLI installer (Linux and macOS).
# Downloads the signed release archive from GitHub Releases, verifies its SHA-256
# against SHA256SUMS.txt, and installs it under ~/.brik64 with a `brik64` launcher.
#
# Usage:  curl -fsSL https://raw.githubusercontent.com/brik64/brik64/main/install/install.sh | bash
# Env:    BRIK64_VERSION   release version without "v" (default: 0.2.0)
#         BRIK64_BASE_URL  release download base (default: https://github.com/brik64/brik64/releases/download)
#         BRIK64_PREFIX    install dir (default: $HOME/.brik64)
#         BRIK64_BIN_DIR   launcher dir (default: $HOME/.local/bin)
set -euo pipefail

VERSION="${BRIK64_VERSION:-0.2.0}"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][A-Za-z0-9._+-]+)?$ ]] || { echo "Invalid version" >&2; exit 1; }
# An explicit BRIK64_VERSION pins that release. sort -V is GNU; hosts whose sort
# rejects -V keep the plain warning (macOS bash 3.2 / BSD sort).
if [ -n "${BRIK64_VERSION:-}" ] && [ "${BRIK64_VERSION}" != "0.2.0" ]; then
  warning="brik64 install: WARNING: BRIK64_VERSION=${BRIK64_VERSION} overrides the default 0.2.0. Run 'unset BRIK64_VERSION' to install the latest release."
  if printf '%s\n' 1 | sort -V >/dev/null 2>&1; then
    oldest="$(printf '%s\n%s\n' "${BRIK64_VERSION}" "0.2.0" | sort -V | head -n1 || true)"
    if [ "${oldest}" = "${BRIK64_VERSION}" ]; then
      warning="${warning} (older than the latest release)"
    fi
  fi
  printf '%s\n' "${warning}" >&2
fi
case "$VERSION" in 0.2.0|0.1.9) ;; *) echo "Outside reviewed release set" >&2; exit 1 ;; esac
BASE_URL="${BRIK64_BASE_URL:-https://github.com/brik64/brik64/releases/download}"
PREFIX="${BRIK64_PREFIX:-$HOME/.brik64}"
BIN_DIR="${BRIK64_BIN_DIR:-$HOME/.local/bin}"
TAG="v${VERSION}"
release_tag="$TAG"
if [ "$VERSION" = "0.1.6" ]; then release_tag="v0.1.6%2Bdocs.1"; fi

fail() { echo "brik64 install: $*" >&2; exit 1; }

command -v node >/dev/null 2>&1 || fail "Node.js 24 or newer is required."
node_major="$(node -p 'process.versions.node.split(".")[0]')"
[ "${node_major}" -ge 24 ] || fail "Node.js 24 or newer is required (found $(node -v))."

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) target="linux-x64" ;;
  Linux-aarch64 | Linux-arm64) target="linux-arm64" ;;
  Darwin-x86_64) target="darwin-x64" ;;
  Darwin-arm64) target="darwin-arm64" ;;
  *) fail "unsupported platform $(uname -s) $(uname -m). Windows uses install/install.ps1." ;;
esac

archive="brik64-cli-${TAG}-${target}.tar.gz"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

echo "Downloading ${archive} (${TAG})"
curl -fsSL "${BASE_URL}/${release_tag}/${archive}" -o "${tmp}/${archive}"
curl -fsSL "${BASE_URL}/${release_tag}/SHA256SUMS.txt" -o "${tmp}/SHA256SUMS.txt"

expected="$(awk -v f="${archive}" '$2 == f || $2 == "*" f { print $1 }' "${tmp}/SHA256SUMS.txt")"
[ -n "${expected}" ] || fail "${archive} is not listed in SHA256SUMS.txt."
if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "${tmp}/${archive}" | awk '{ print $1 }')"
else
  actual="$(shasum -a 256 "${tmp}/${archive}" | awk '{ print $1 }')"
fi
[ "${expected}" = "${actual}" ] || fail "SHA-256 mismatch for ${archive}. Aborting."
echo "SHA-256 verified: ${actual}"

case "$archive" in
  brik64-cli-v0.1.9-darwin-arm64.tar.gz) reviewed=91260b9a8be1dd5627a6775f660c6a69c9ebfe1fbfb46c08d9b5d7ded2314222 ;;
  brik64-cli-v0.1.9-darwin-x64.tar.gz) reviewed=89a879a46f3732a25a433a1431010c2dccd29e31251de16df0fca263fb690ff7 ;;
  brik64-cli-v0.1.9-linux-arm64.tar.gz) reviewed=4ab209806bc06ba2db2377626388bcadc7a9fe161bfc26fa87baa64c7c024304 ;;
  brik64-cli-v0.1.9-linux-x64.tar.gz) reviewed=9734827a140264f7ae20aab9f3c9f855b35ce3a52ffe8096230ca6bd669ef579 ;;
  brik64-cli-v0.2.0-darwin-arm64.tar.gz) reviewed=02e57f52482c0da803202c980c419be4f68ebd8aee1679b76e920c0201ea2e71 ;;
  brik64-cli-v0.2.0-darwin-x64.tar.gz) reviewed=3edd9eec5c721ae0953baa9b0466b573c4f71174179520bc6d4f92f75cb3901c ;;
  brik64-cli-v0.2.0-linux-arm64.tar.gz) reviewed=b245e48baf5991c4d0c4239874c35aea215762ac57a3030b8f9acbc94a33fe6f ;;
  brik64-cli-v0.2.0-linux-x64.tar.gz) reviewed=bf01a9e3152b616bef47f281371267d666e1a785b03b0f69b243855be5205fe2 ;;
  *) fail "Outside reviewed release set" ;;
esac
[ "$actual" = "$reviewed" ] || fail "Unreviewed release archive"
mkdir -p "${tmp}/package"
tar -xzf "${tmp}/${archive}" -C "${tmp}/package" --strip-components=1
if [ "$VERSION" = "0.2.0" ]; then
  node - "${tmp}/package" "$VERSION" <<'BRIK64_POLICY' || fail "Release policy validation failed."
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
BRIK64_POLICY
fi
if [ "$VERSION" = "0.1.9" ] || [ "$VERSION" = "0.1.8" ] || [ "$VERSION" = "0.1.7" ] || [ "$VERSION" = "0.1.6" ]; then
  for field in "- Package version: \`$VERSION\`" "- Built-in key id: \`public-v${VERSION//./}\`" '- Telemetry: off by default.'; do
    grep -Fq -- "$field" "${tmp}/package/README.md" || fail "Missing or inconsistent release README."
  done
fi
mkdir -p "${PREFIX}" "${BIN_DIR}"
# Stage beside the destination. Never remove the active installation.
PREFIX="$(cd "$PREFIX" && pwd -P)"
pending="$(mktemp -d "$PREFIX/.install.XXXXXXXX")"
trap 'rm -rf "$tmp" "$pending"' EXIT
mv "${tmp}/package" "$pending/package"
if [ "$VERSION" = "0.2.0" ]; then
  # Consistency check only. Publisher authentication requires a verified signature.
  node - "$pending/package/bin/brik64.cjs" "$VERSION" "$tmp" <<'BRIK64_IDENTITY' || fail "Runtime identity mismatch."
const [exe, version, home] = process.argv.slice(2)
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
BRIK64_IDENTITY
else
  node "$pending/package/bin/brik64.cjs" --version
fi
node - "$PREFIX" "$BIN_DIR" "$pending" "$TAG" "$actual" <<'BRIK64_ACTIVATE'
const fs = require('node:fs')
const path = require('node:path')
const [prefix, bin, pending, tag, digest] = process.argv.slice(2)
const staged = path.join(pending, 'package')
const stat = p => fs.lstatSync(p, {throwIfNoEntry:false})
function same(a,b) {
  const x = stat(a), y = stat(b)
  if (!x || !y || x.isSymbolicLink() || y.isSymbolicLink()) return false
  if (x.isFile()) return y.isFile() && y.nlink === 1 && x.size === y.size &&
    (x.mode & 0o111) === (y.mode & 0o111) &&
    fs.readFileSync(a).equals(fs.readFileSync(b))
  if (!x.isDirectory() || !y.isDirectory()) return false
  const names = fs.readdirSync(a)
  return names.length === fs.readdirSync(b).length &&
    names.every(n => same(path.join(a,n),path.join(b,n)))
}
let dest = path.join(prefix, tag)
if (stat(dest) && !same(staged,dest)) dest += '-' + digest
if (!stat(dest)) fs.renameSync(staged,dest)
else if (!same(staged,dest)) throw Error('Conflicting installation')
const current = path.join(prefix,'current')
if (stat(current) && !stat(current).isSymbolicLink()) throw Error('Unexpected current path')
const link = path.join(pending,'next')
fs.symlinkSync(dest,link)
const launcher = path.join(bin,'brik64')
const tmp = fs.mkdtempSync(path.join(bin,'.launcher-'))
try {
  const command = path.join(current,'bin/brik64.cjs').replaceAll("'", "'\\''")
  const file = path.join(tmp,'brik64')
  fs.writeFileSync(file, "#!/usr/bin/env sh\nexec node '"+command+"' \"$@\"\n", {mode:0o755,flag:'wx'})
  fs.accessSync(file,fs.constants.X_OK)
  fs.renameSync(file,launcher)
  fs.renameSync(link,current)
} finally {
  fs.rmSync(tmp,{recursive:true,force:true})
}
console.log('Installed brik64',tag,'to',dest)
BRIK64_ACTIVATE
case ":${PATH}:" in
  *":${BIN_DIR}:"*) ;;
  *) echo "Add ${BIN_DIR} to your PATH to run \`brik64\`." ;;
esac
test -x "${BIN_DIR}/brik64"

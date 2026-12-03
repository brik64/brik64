#!/usr/bin/env bash
# BRIK64 CLI installer (Linux and macOS).
# Downloads the signed release archive from GitHub Releases, verifies its SHA-256
# against SHA256SUMS.txt, and installs it under ~/.brik64 with a `brik64` launcher.
#
# Usage:  curl -fsSL https://raw.githubusercontent.com/brik64/brik64/main/install/install.sh | bash
# Env:    BRIK64_VERSION   release version without "v" (default: 0.1.2)
#         BRIK64_BASE_URL  release download base (default: https://github.com/brik64/brik64/releases/download)
#         BRIK64_PREFIX    install dir (default: $HOME/.brik64)
#         BRIK64_BIN_DIR   launcher dir (default: $HOME/.local/bin)
set -euo pipefail

VERSION="${BRIK64_VERSION:-0.1.2}"
BASE_URL="${BRIK64_BASE_URL:-https://github.com/brik64/brik64/releases/download}"
PREFIX="${BRIK64_PREFIX:-$HOME/.brik64}"
BIN_DIR="${BRIK64_BIN_DIR:-$HOME/.local/bin}"
TAG="v${VERSION}"

fail() { echo "brik64 install: $*" >&2; exit 1; }

command -v node >/dev/null 2>&1 || fail "Node.js 20 or newer is required."
node_major="$(node -p 'process.versions.node.split(".")[0]')"
[ "${node_major}" -ge 20 ] || fail "Node.js 20 or newer is required (found $(node -v))."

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
curl -fsSL "${BASE_URL}/${TAG}/${archive}" -o "${tmp}/${archive}"
curl -fsSL "${BASE_URL}/${TAG}/SHA256SUMS.txt" -o "${tmp}/SHA256SUMS.txt"

expected="$(awk -v f="${archive}" '$2 == f || $2 == "*" f { print $1 }' "${tmp}/SHA256SUMS.txt")"
[ -n "${expected}" ] || fail "${archive} is not listed in SHA256SUMS.txt."
if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "${tmp}/${archive}" | awk '{ print $1 }')"
else
  actual="$(shasum -a 256 "${tmp}/${archive}" | awk '{ print $1 }')"
fi
[ "${expected}" = "${actual}" ] || fail "SHA-256 mismatch for ${archive}. Aborting."
echo "SHA-256 verified: ${actual}"

mkdir -p "${PREFIX}" "${BIN_DIR}"
rm -rf "${PREFIX}/${TAG}"
mkdir -p "${PREFIX}/${TAG}"
tar -xzf "${tmp}/${archive}" -C "${PREFIX}/${TAG}" --strip-components=1
ln -sfn "${PREFIX}/${TAG}" "${PREFIX}/current"

cat > "${BIN_DIR}/brik64" <<LAUNCHER
#!/usr/bin/env sh
exec node "${PREFIX}/current/bin/brik64.cjs" "\$@"
LAUNCHER
chmod +x "${BIN_DIR}/brik64"

echo "Installed brik64 ${VERSION} to ${PREFIX}/${TAG}"
case ":${PATH}:" in
  *":${BIN_DIR}:"*) ;;
  *) echo "Add ${BIN_DIR} to your PATH to run \`brik64\`." ;;
esac
"${BIN_DIR}/brik64" --version

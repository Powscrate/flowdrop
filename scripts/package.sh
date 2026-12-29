#!/usr/bin/env sh
# Builds the Linux x86_64 release archive into dist/:
#   dist/flowdrop-<version>-linux-x86_64.tar.gz
#   dist/flowdrop-<version>-linux-x86_64.tar.gz.sha256
#
# Checks before packing: the gate passes, the release binary has no RUNPATH (a run-time search path
# in /tmp or elsewhere would let a local user plant a library), and the binary runs `version`.
# Requires `blood` on PATH, the OpenSSL development symlinks, and optionally `patchelf` (used to
# strip a RUNPATH that the build sandbox adds; a release toolchain should not add one).
set -eu
cd "$(dirname "$0")/.."

VERSION=$(sed -n 's/^ *version: "\([^"]*\)".*/\1/p' package.blood | head -n 1)
NAME="flowdrop-${VERSION}-linux-x86_64"
OUT="dist/${NAME}"

sh scripts/check.sh

rm -rf "dist/${NAME}" "dist/${NAME}.tar.gz" "dist/${NAME}.tar.gz.sha256"
mkdir -p "${OUT}"
blood build --release -o "${OUT}/flowdrop"

if command -v patchelf >/dev/null 2>&1; then
    patchelf --remove-rpath "${OUT}/flowdrop"
fi
if readelf -d "${OUT}/flowdrop" | grep -q -e RUNPATH -e RPATH; then
    echo "package: the binary still has a RUNPATH; refusing to pack" >&2
    exit 1
fi

"${OUT}/flowdrop" version
cp docs/GUIDE_INSTALLATION.md "${OUT}/README.md"
cp LICENSE "${OUT}/LICENSE"

tar -C dist -czf "dist/${NAME}.tar.gz" "${NAME}"
(cd dist && sha256sum "${NAME}.tar.gz" > "${NAME}.tar.gz.sha256")
cat "dist/${NAME}.tar.gz.sha256"

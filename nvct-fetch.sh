#!/usr/bin/env bash
# Fetch + verify the NVIDIA Container Toolkit binaries (nvidia-ctk,
# nvidia-cdi-hook, ...) from NVIDIA's stable apt repo and stage them for
# nvct-install.sh. We extract the prebuilt amd64 .deb rather than build the Go
# sources -- the binaries are the redistributable artifact NVIDIA ships.
#
# CDI mode only: we take the -base package (nvidia-ctk + hooks + runtime), which
# is all that `docker run --device nvidia.com/gpu=all` needs. libnvidia-container
# is deliberately not used.
set -euo pipefail

NVCT_VERSION="1.19.1-1"
DEB="nvidia-container-toolkit-base_${NVCT_VERSION}_amd64.deb"
URL="https://nvidia.github.io/libnvidia-container/stable/deb/amd64/${DEB}"
SHA256="b6c5b4e77a28cde0197cc0e64edf75538604775d9f8aea502cef667e7e5b2132"

if [ "${OECORE_TARGET_ARCH:-}" != "x86_64" ]; then
  echo "ERROR: ext-nvidia-container-toolkit supports x86_64 only (got '${OECORE_TARGET_ARCH:-unset}')" >&2
  exit 1
fi

STAGE="${AVOCADO_BUILD_DIR}/nvct"
rm -rf "$STAGE"
mkdir -p "$STAGE/dl" "$STAGE/root"

cd "$STAGE/dl"
if [ ! -f "$DEB" ]; then
  echo "Fetching $URL"
  curl -fSL --retry 3 --retry-delay 2 -o "${DEB}.partial" "$URL"
  mv "${DEB}.partial" "$DEB"
fi
echo "${SHA256}  ${DEB}" | sha256sum -c -

# A .deb is an ar archive containing data.tar.{zst,xz,gz}; extract the payload.
ar x "$DEB"
extracted=""
for d in data.tar.*; do
  [ -f "$d" ] || continue
  tar -xf "$d" -C "$STAGE/root" && extracted=1
done
[ -n "$extracted" ] || { echo "ERROR: no data.tar.* payload in $DEB" >&2; exit 1; }

if [ ! -x "$STAGE/root/usr/bin/nvidia-ctk" ]; then
  echo "ERROR: nvidia-ctk not found in extracted package" >&2
  exit 1
fi

echo "Staged NVIDIA Container Toolkit ${NVCT_VERSION}:"
ls -1 "$STAGE/root/usr/bin"

#!/usr/bin/env bash
# Install the NVIDIA Container Toolkit binaries into the extension sysroot.
# The generated CDI spec references nvidia-cdi-hook, so install the whole
# /usr/bin set from the package, not just nvidia-ctk.
set -euo pipefail

: "${AVOCADO_BUILD_EXT_SYSROOT:?AVOCADO_BUILD_EXT_SYSROOT not set}"

STAGE="${AVOCADO_BUILD_DIR}/nvct"
SRC="$STAGE/root/usr/bin"
DEST="$AVOCADO_BUILD_EXT_SYSROOT/usr/bin"

install -d "$DEST"
for b in "$SRC"/*; do
  install -m 0755 "$b" "$DEST/"
done

echo "Installed NVIDIA Container Toolkit binaries:"
ls -1 "$DEST"

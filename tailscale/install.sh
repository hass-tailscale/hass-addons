#! /bin/sh
set -eu

echo "ARGS: $@"

BUILD_ARCH="$1"
TAILSCALE_VERSION="$2"

echo "Downloading tailscale $TAILSCALE_VERSION for $BUILD_ARCH"

# Convert hass arch to tailscale
case "$BUILD_ARCH" in
    "armhf" | "armv7")
        TAILSCALE_ARCH="arm"
    ;;
    "aarch64")
        TAILSCALE_ARCH="arm64"
    ;;
    "amd64")
        TAILSCALE_ARCH="amd64"
    ;;
    "i386")
        TAILSCALE_ARCH="386"
    ;;
esac

TARBALL="tailscale_${TAILSCALE_VERSION}_${TAILSCALE_ARCH}.tgz"
URL="https://pkgs.tailscale.com/stable/${TARBALL}"

wget "$URL" -O "/tmp/${TARBALL}"

# Tailscale publishes each package's SHA-256 at the package URL plus ".sha256".
EXPECTED=$(wget -q "${URL}.sha256" -O - | cut -d' ' -f1 | tr 'A-F' 'a-f')
if [ "${#EXPECTED}" -ne 64 ] || [ -n "$(printf '%s' "$EXPECTED" | tr -d '0-9a-f')" ]; then
    echo "ERROR: Could not download the checksum for ${TARBALL}. Try rebuilding the add-on later."
    exit 1
fi
if ! echo "${EXPECTED}  /tmp/${TARBALL}" | sha256sum -c -; then
    echo "ERROR: ${TARBALL} does not match its published checksum. Try rebuilding the add-on later."
    exit 1
fi

tar xzf "/tmp/${TARBALL}"
rm -f "/tmp/${TARBALL}"
mv "tailscale_${TAILSCALE_VERSION}_${TAILSCALE_ARCH}"/tailscale* /bin
rm -rf "tailscale_${TAILSCALE_VERSION}_${TAILSCALE_ARCH}"

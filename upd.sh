#!/bin/bash
set -euo pipefail

# Get new version info
DETAILS=$(curl -fsSL -H 'X-Ubuntu-Series: 16' https://api.snapcraft.io/api/v1/snaps/details/termius-beta)
URL=$(printf '%s' "$DETAILS" | jq -r '.download_url' | cut -d "_" -f2)
VER=$(printf '%s' "$DETAILS" | jq -r '.version')

CURRENT_VER=$(grep '^pkgver=' PKGBUILD | cut -d= -f2)
if [ "$VER" = "$CURRENT_VER" ]; then
    printf "Already up to date (%s).\n" "$VER"
    exit 0
fi

# Update PKGBUILD
sed -i "s/_[0-9]\+.snap/_$URL/g" PKGBUILD
sed -i "s/^pkgver=.*/pkgver=$VER/" PKGBUILD

# Calc new hash
updpkgsums

# Build & install pkg
makepkg -si

# Update .SRCINFO
makepkg --printsrcinfo > .SRCINFO

# Git ops
git add .SRCINFO PKGBUILD
git commit -m "Update to $VER"

# Cleanup
rm -rf pkg/ src/ *.snap *.pkg.tar.zst

printf "\nAll done!\nRemember to git push!\n"

#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing Brave..."

KEYRING="/usr/share/keyrings/brave-browser-archive-keyring.gpg"
SOURCE_FILE="/etc/apt/sources.list.d/brave-browser-release.sources"
base_url="https://brave-browser-apt-release.s3.brave.com"
workdir=$(mktemp -d)
trap 'rm -f -- "$workdir/keyring" "$workdir/sources"; rmdir -- "$workdir"' EXIT

# Finish both downloads before touching the active APT configuration.
curl -fsSL --retry 3 "$base_url/brave-browser-archive-keyring.gpg" -o "$workdir/keyring"
curl -fsSL --retry 3 "$base_url/brave-browser.sources" -o "$workdir/sources"
if [[ ! -s "$workdir/keyring" || ! -s "$workdir/sources" ]]; then
  echo 'Brave returned an empty keyring or source file.' >&2
  exit 1
fi

sudo install -C -m 0644 "$workdir/keyring" "$KEYRING"
sudo install -C -m 0644 "$workdir/sources" "$SOURCE_FILE"

sudo apt-get update
sudo apt-get install -y brave-browser

echo "Brave installed."

#!/usr/bin/env bash
set -euo pipefail
omarchy pkg add firefox firefox-developer-edition geoclue

if [[ -z ${DISPLAY:-}${WAYLAND_DISPLAY:-} ]]; then
  echo 'Firefox installed. No desktop session; skipping default browser setup.'
  exit 0
fi
omarchy default browser firefox

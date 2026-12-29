#!/usr/bin/env bash
set -euo pipefail

target=${1:-}
if [[ -z $target ]]; then
  echo 'Usage: bash wsl/dropbox.sh /mnt/c/Users/<user>/Dropbox' >&2
  exit 2
fi
link="$HOME/Dropbox"

if [[ ! -d "$target" ]]; then
  echo "Expected an existing Dropbox directory: $target" >&2
  exit 1
fi
target=$(realpath -e -- "$target")

if [[ -L "$link" ]]; then
  if [[ "$link" -ef "$target" ]]; then
    echo "Dropbox symlink already correct: $link -> $target"
    exit 0
  fi

  echo "Refusing to replace existing symlink: $link -> $(readlink "$link")" >&2
  exit 1
fi

if [[ -e "$link" ]]; then
  echo "Refusing to replace existing path: $link" >&2
  exit 1
fi

ln -sT -- "$target" "$link"
echo "Created symlink: $link -> $target"

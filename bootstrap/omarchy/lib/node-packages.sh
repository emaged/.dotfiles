#!/usr/bin/env bash
# Called by the bootstrap and the home mise Node postinstall hook.
set -euo pipefail
source "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/common.sh"

node_dir=${1:?expected Node installation directory}
[[ -x $node_dir/bin/node && -x $node_dir/bin/npm ]] || die "Missing Node or npm in $node_dir/bin"
export PATH="$node_dir/bin:$PATH"
export npm_config_prefix="$node_dir"
ensure_user_npm_prefix
load_packages npm

missing=()
for package in "${packages[@]}"; do
  if ! npm list -g --depth=0 "$package" >/dev/null 2>&1; then
    missing+=("$package")
  fi
done
if (( ${#missing[@]} )); then
  npm install -g -- "${missing[@]}"
fi

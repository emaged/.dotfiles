#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
ensure_mise_tool node
bash "$BOOTSTRAP_DIR/lib/node-packages.sh" "$(mise -C "$HOME" where node)"
ensure_mise_tool npm:@mermaid-js/mermaid-cli
omarchy install ai cli codex
omarchy install ai cli copilot
generate_completion codex codex completion zsh

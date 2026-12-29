#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update
sudo apt-get install -y ca-certificates curl git gnupg python3 python3-venv stow unzip xz-utils

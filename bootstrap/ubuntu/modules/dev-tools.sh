#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

# Java 25 is required by the Eclipse bundles shipped with JDT LS.
apt_packages=(
  apt-file bat bc btm cmake cpio fd-find gnupg
  imagemagick inotify-tools lua5.1 maven meson mkcert ninja-build openjdk-25-jdk python3
  ruby-full ruby-dev build-essential ripgrep wget zoxide software-properties-common texlive-latex-base
  openjfx openjfx-source udiskie wev
)

# These packages vary between LTS archives; retain the same CLI capabilities.
mise_tools=()
for tool in eza gdu glab lazygit git-delta tectonic; do
  if apt_has_package "$tool"; then
    apt_packages+=("$tool")
  else
    case "$tool" in
      git-delta) mise_tools+=(delta) ;;
      tectonic) mise_tools+=(github:tectonic-typesetting/tectonic) ;;
      *) mise_tools+=("$tool") ;;
    esac
  fi
done

optional_missing=()
for version in 21 17 11 8; do
  for suffix in jdk source; do
    package="openjdk-$version-$suffix"
    if apt_has_package "$package"; then
      apt_packages+=("$package")
    else
      optional_missing+=("$package")
    fi
  done
done
if ((${#optional_missing[@]})); then
  printf 'Optional Java packages unavailable in this release: %s\n' "${optional_missing[*]}"
fi

sudo apt-get install -y "${apt_packages[@]}"
for tool in "${mise_tools[@]}"; do
  ensure_mise_tool "$tool"
done

link_command bat /usr/bin/batcat
link_command fd /usr/bin/fdfind
sudo apt-file update

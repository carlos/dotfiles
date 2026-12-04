#!/usr/bin/env bash
# Fonts that have no Homebrew cask. Fonts with a cask go in the Brewfile.
set -euo pipefail

FONT_DIR="${HOME}/Library/Fonts"

# OpenMono (https://openmono.com): Iosevka-based coding font, pinned release.
OPENMONO_VERSION="1.001"

# install_openmono ZIP_NAME FILE_PREFIX STYLE...
# Downloads ZIP_NAME-<version>.zip and copies FILE_PREFIX-<style>.ttf for each
# style, unless all of them are already installed.
install_openmono() {
  local zip="$1" prefix="$2"
  shift 2
  local style missing=0
  for style in "$@"; do
    [[ -f "${FONT_DIR}/${prefix}-${style}.ttf" ]] || missing=1
  done
  if (( ! missing )); then
    echo "${prefix} already installed."
    return
  fi

  echo "Installing ${prefix} ${OPENMONO_VERSION}..."
  local tmp
  tmp="$(mktemp -d)"
  curl -fsSL -o "${tmp}/font.zip" \
    "https://github.com/anomalyco/openmono/releases/download/v${OPENMONO_VERSION}/${zip}-${OPENMONO_VERSION}.zip"
  unzip -q "${tmp}/font.zip" -d "${tmp}/x"
  mkdir -p "$FONT_DIR"
  for style in "$@"; do
    find "${tmp}/x" -path "*/ttf/${prefix}-${style}.ttf" -exec cp {} "$FONT_DIR/" \;
  done
  rm -rf "$tmp"
}

# OpenMono Nerd: Nerd Font icons built in.
install_openmono OpenMonoNerd OpenMonoNerd Regular Bold Italic BoldItalic

# OpenMono, normal width only (all weights, upright and italic). Rex uses it.
weights=(Thin ExtraLight Light Regular Medium SemiBold Bold ExtraBold Black)
styles=()
for w in "${weights[@]}"; do
  if [[ $w == Regular ]]; then styles+=(Regular Italic); else styles+=("$w" "${w}Italic"); fi
done
install_openmono OpenMono OpenMono "${styles[@]}"

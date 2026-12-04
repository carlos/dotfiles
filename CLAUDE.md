# CLAUDE.md

This file provides guidance to AI coding agents when working with code in this repository.

## Overview

Personal macOS dotfiles **and full machine bootstrap**, managed entirely with [mise](https://mise.jdx.dev/) (`mise bootstrap`, an experimental feature — `experimental = true` is set in `mise/config.toml`). This replaced an earlier GNU Stow setup, which itself replaced chezmoi; a separate `~/Projects/Personal/macos-supplement` scripts repo was folded in here and retired.

Everything is declared in two TOML files:

- **`mise.toml`** (repo root) — the bootstrap config:
  - `[dotfiles]` — `"~/target" = "repo-relative-source"` symlink mappings (replaces Stow). Sources resolve relative to the repo root.
  - `[bootstrap.repos]` — external clones (zsh-autoenv → `~/.zsh-autoenv`).
  - `[bootstrap.macos.defaults]` — declarative `defaults write` entries, one table per domain.
  - `[tasks]` — `xcode` (CLT), `homebrew` (installs brew if missing + `brew bundle` on the root `Brewfile`), `macos-extras` (runs `tasks/macos-extras.sh`), `fonts` (runs `tasks/fonts.sh`: fonts with no Homebrew cask, currently OpenMono and OpenMono Nerd), `rex` (runs `tasks/rex.sh`: Rex theme/font live in app preferences, not `init.lua`; custom themes come from `rex/themes.json`), and `bootstrap` (depends on all of them; runs as bootstrap step 10).
- **`mise/config.toml`** — the *global* mise config, symlinked to `~/.config/mise/config.toml` by the `[dotfiles]` section. Holds `[tools]` (java temurin LTS, node lts, python 3.x) and `[settings]`. Tools here are machine-global; do not put them in the repo-root `mise.toml` (that would scope them to this project only).

`tasks/macos-extras.sh` exists because some defaults can't be expressed declaratively: `-currentHost` writes, `-dict-add` entries, and values needing `$HOME` expansion (screenshot location). Add new odd-shaped defaults there; plain key/values go in `[bootstrap.macos.defaults]`.

The config dirs (`zsh/`, `git/`, `ghostty/`, `kitty/`, `rex/`, `tmux/`, `zed/`, `p10k/`, `1password/`, `rectangle/`) keep the Stow-era layout: each mirrors the path under `$HOME`. HOME files are symlinks into this repo, so **editing a repo file edits the live config immediately**.

## Common commands

```bash
mise bootstrap --dry-run           # preview all steps
mise bootstrap --yes               # converge the whole machine (idempotent)
mise bootstrap --only dotfiles     # just re-link dotfiles
mise bootstrap dotfiles status     # link state of every managed dotfile
mise run homebrew                  # just brew install + brew bundle
brew bundle dump -f --all --describe --file=Brewfile   # regenerate Brewfile
```

Fresh machine: `curl https://mise.run | sh`, clone this repo, `mise trust`, `mise bootstrap --yes` (see README).

## Gotchas

- `~/.zshrc` activates mise via `eval "$(~/.local/bin/mise activate zsh)"` — mise is installed by the curl installer to `~/.local/bin`, *not* by Homebrew. Don't add `brew "mise"` to the Brewfile (two installs would fight).
- `mise activate` (not shims) is required for `JAVA_HOME` to be set automatically.
- mise reads project-local `.tool-versions`/`.nvmrc` etc. as idiomatic version files (enabled in `[settings]`).
- New dotfile? Add the file under its config dir here **and** add a `[dotfiles]` entry in `mise.toml`.
- Editing `[dotfiles]`/`[bootstrap.*]` sections: validate cheaply with `mise bootstrap dotfiles status` or `--dry-run` before applying.
- `mise.toml` must be trusted (`mise trust`) after cloning or config edits on a new machine.

## Known issues

The `nvim` config was lost in the chezmoi→Stow migration: `~/.config/nvim` is a dangling symlink to a `nvim/` dir that doesn't exist on any branch. Recovery is deliberately deferred; if it ever happens, restore `nvim/` from a backup and add a `[dotfiles]` entry.

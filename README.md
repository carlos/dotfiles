# dotfiles

Dotfiles and full machine bootstrap for macOS, managed with [mise](https://mise.jdx.dev/) ([bootstrap](https://mise.jdx.dev/bootstrap.html)).

One tool handles everything declaratively from [mise.toml](mise.toml):

- `[dotfiles]` — symlinks configs from this repo into `$HOME`
- `[bootstrap.repos]` — clones external repos (zsh-autoenv)
- `[bootstrap.macos.defaults]` — writes macOS system/app defaults
- `[tools]` (in [mise/config.toml](mise/config.toml), symlinked to `~/.config/mise/config.toml`) — dev runtimes (java, node, python)
- `[tasks]` — Xcode CLT, Homebrew + `Brewfile`, and the few non-declarative defaults

## Installation

On a fresh machine:

```bash
# 1. Install mise (installs to ~/.local/bin/mise)
curl https://mise.run | sh

# 2. Clone this repository
mkdir -p ~/Projects/Personal && cd ~/Projects/Personal
git clone https://github.com/carlos/dotfiles && cd dotfiles

# 3. Trust the config and bootstrap everything
~/.local/bin/mise trust
~/.local/bin/mise bootstrap --yes
```

Re-running is safe — every step converges (anything already in its desired state is skipped). Useful variations:

```bash
mise bootstrap --dry-run          # preview without changing anything
mise bootstrap --only dotfiles    # just re-link dotfiles
mise bootstrap --skip macos       # skip macOS defaults
mise bootstrap dotfiles status    # show link state of every managed dotfile
```

## Managed dotfiles

| Target in `$HOME`                                             | Source in repo               |
|---------------------------------------------------------------|------------------------------|
| `.zshrc`, `.zprofile`                                          | `zsh/`                       |
| `.gitconfig`, `.gitignore_global`                              | `git/`                       |
| `.p10k.zsh`                                                    | `p10k/`                      |
| `.config/kitty/`                                               | `kitty/`                     |
| `.config/rex/init.lua`                                        | `rex/`                       |
| `.config/zed/settings.json`                                    | `zed/`                       |
| `.config/1Password/ssh/agent.toml`                             | `1password/`                 |
| `Library/Application Support/Rectangle/RectangleConfig.json`   | `rectangle/`                 |
| `.config/mise/config.toml`                                     | `mise/config.toml`           |

## Software

The `Brewfile` contains the list of all of the software and applications I have installed on my Mac, including Homebrew formulae, Homebrew casks, fonts, Mac App Store applications, and Visual Studio Code plugins. `mise bootstrap` installs them via the `homebrew` task; to run just that step:

```bash
mise run homebrew
```

To export the current set of applications and packages run `brew bundle dump -f --file=Brewfile `. This command will regenerate the Brewfile and include the brief description of each package.

> **Why not `[bootstrap.packages]`?** Mise bootstrap has its own declarative
> package section, but I'm not using it (at least for now): it has no support
> for Visual Studio Code extensions, and its export command
> (`mise bootstrap packages prune --manager brew`) only covers Homebrew
> formulae — not casks, Mac App Store apps, or VS Code extensions. The
> Brewfile handles all four, so it stays the single source of truth and the
> `homebrew` task installs from it.

Dev runtimes are pinned in [mise/config.toml](mise/config.toml) (java temurin LTS, node LTS, latest python 3). Project-local version files (`.nvmrc`, `.java-version`, `.python-version`) are respected.

### Coding Fonts

* [FiraCode](https://github.com/tonsky/FiraCode)
* [IBM Plex Mono](https://www.ibm.com/plex/)
* [Iosevka](https://github.com/be5invis/Iosevka)
* [JetBrains Mono](https://www.jetbrains.com/lp/mono/)
* [M+ Nerd Font](https://www.nerdfonts.com/font-downloads) (M+CodeLat50 Nerd Font Mono, used by kitty and Ghostty)
* [OpenMono](https://openmono.com) and OpenMono Nerd (no Homebrew cask; installed by `tasks/fonts.sh`, OpenMono is used by Rex)

## Manual setup

`mise bootstrap` runs unattended, but a few Brewfile entries have steps it
cannot complete on its own:

- **Casks with privileged installers** (`docker-desktop`, `displaylink`, and
  occasionally `visual-studio-code` upgrades) — their install/upgrade runs
  `sudo` (package installers, launchctl cleanup), so they fail in a
  truly unattended run. The `homebrew` task sets `raw = true` so your terminal
  is attached and sudo can prompt — just enter your password when asked (in a
  session with no terminal, the prompt hangs; Ctrl+C is safe):

  ```bash
  mise run homebrew
  # or equivalently: brew bundle --file=Brewfile
  ```

- **DisplayLink Manager** (`cask "displaylink"`) — recommended for use with an
  external monitor. After the cask installs, launch the app once and grant the
  screen recording permission it requests; DisplayLink docks can't drive a
  display without it.

- **Mac App Store apps** (`mas` entries) — require being signed in to the App
  Store app on a fresh machine before `mas` can install anything.

- **Rex theme and font** — Rex keeps these in app preferences, not
  `init.lua`. The `rex` task (`tasks/rex.sh`) writes them, including the
  custom Catppuccin themes from `rex/themes.json`. It skips the write while
  Rex is running (Rex would overwrite it), so quit Rex and run
  `mise run rex` if it says so. After changing themes in Rex, refresh the
  repo copy:

  ```bash
  defaults export com.superlogical.rex - | python3 -I -c 'import io,plistlib,sys; sys.stdout.buffer.write(plistlib.load(io.BytesIO(sys.stdin.buffer.read()))["Workspace.customThemes"])' > rex/themes.json
  ```

## License

MIT License. See `LICENSE`.

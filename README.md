# dotfiles

Personal dotfiles for macOS and CachyOS (Arch Linux).

## What's included

| Tool | Config |
|------|--------|
| **git** | `.gitconfig`, `.git-branch-pretty` (pretty branch listing) |
| **zsh** | `.zshrc`, `.zprofile` (Oh My Zsh + `z` + starship + lazy NVM) |
| **starship** | `starship.toml` (Catppuccin Mocha prompt) |
| **zed** | `settings.json` (ESLint, Ayu Mirage dark theme) |
| **kitty** | `kitty.conf`, `current-theme.conf` (Catppuccin Macchiato) |

## Install

```bash
git clone https://github.com/pedro-gbf/dotfiles.git ~/repos/dotfiles
cd ~/repos/dotfiles
chmod +x install.sh
./install.sh
```

To skip package installation (e.g. packages already installed):

```bash
./install.sh --skip-packages
```

## Structure

```
dotfiles/
├── install.sh
├── git/
│   ├── gitconfig
│   └── git-branch-pretty
├── zsh/
│   ├── zshrc
│   └── zprofile
└── config/
    ├── starship/
    │   └── starship.toml
    ├── zed/
    │   └── settings.json
    └── kitty/
        ├── kitty.conf
        └── current-theme.conf
```

## Cross-platform notes

- **macOS**: packages installed via [Homebrew](https://brew.sh). NVM loaded from `/opt/homebrew/opt/nvm`.
- **CachyOS / Arch**: packages installed via `pacman` + `yay` (AUR). NVM loaded from `~/.nvm`.
- zsh plugins (autosuggestions, syntax-highlighting) are sourced from the correct path per OS automatically.

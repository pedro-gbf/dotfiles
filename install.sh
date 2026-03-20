#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Colors ─────────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC}   $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERR]${NC}  $1"; exit 1; }

# ── OS detection ───────────────────────────────────────────────────────────────
OS="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ -f /etc/arch-release ]]; then
    OS="arch"
fi
info "Detected OS: $OS"

# ── Symlink helper ─────────────────────────────────────────────────────────────
link() {
    local src="$1" dst="$2"
    local dst_dir; dst_dir="$(dirname "$dst")"
    mkdir -p "$dst_dir"
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        warn "Backing up existing $dst → $dst.bak"
        mv "$dst" "$dst.bak"
    fi
    ln -sf "$src" "$dst"
    success "$dst → $src"
}

# ── Package installation ───────────────────────────────────────────────────────
install_packages() {
    info "Installing packages..."
    if [[ "$OS" == "macos" ]]; then
        if ! command -v brew &>/dev/null; then
            error "Homebrew not found. Install it from https://brew.sh"
        fi
        brew install git delta starship nvm rbenv zsh-autosuggestions zsh-syntax-highlighting zoxide
        brew install --cask kitty zed
    elif [[ "$OS" == "arch" ]]; then
        local aur_helper="yay"
        if ! command -v yay &>/dev/null; then
            warn "yay not found, falling back to pacman for AUR packages."
            aur_helper="sudo pacman"
        fi
        sudo pacman -S --needed --noconfirm git git-delta starship nvm rbenv \
            zsh-autosuggestions zsh-syntax-highlighting zoxide kitty
        $aur_helper -S --needed --noconfirm zed
    else
        warn "Unknown OS — skipping package installation. Install manually."
    fi
}

# ── Oh My Zsh ──────────────────────────────────────────────────────────────────
install_omz() {
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        info "Installing Oh My Zsh..."
        RUNZSH=no CHSH=no sh -c \
            "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    else
        info "Oh My Zsh already installed, skipping."
    fi
}

# ── Symlinks ───────────────────────────────────────────────────────────────────
create_symlinks() {
    info "Creating symlinks..."

    # Git
    link "$DOTFILES_DIR/git/gitconfig"        "$HOME/.gitconfig"
    link "$DOTFILES_DIR/git/git-branch-pretty" "$HOME/.git-branch-pretty"
    chmod +x "$DOTFILES_DIR/git/git-branch-pretty"

    # Zsh
    link "$DOTFILES_DIR/zsh/zshrc"   "$HOME/.zshrc"
    link "$DOTFILES_DIR/zsh/zprofile" "$HOME/.zprofile"

    # Starship
    link "$DOTFILES_DIR/config/starship/starship.toml" "$HOME/.config/starship.toml"

    # Zed
    link "$DOTFILES_DIR/config/zed/settings.json" "$HOME/.config/zed/settings.json"

    # Kitty
    link "$DOTFILES_DIR/config/kitty/kitty.conf"          "$HOME/.config/kitty/kitty.conf"
    link "$DOTFILES_DIR/config/kitty/current-theme.conf"  "$HOME/.config/kitty/current-theme.conf"
}

# ── Main ───────────────────────────────────────────────────────────────────────
main() {
    echo ""
    echo "  dotfiles installer — pedro-gbf"
    echo "  ================================"
    echo ""

    if [[ "${1:-}" == "--skip-packages" ]]; then
        warn "Skipping package installation (--skip-packages)"
    else
        install_packages
    fi

    install_omz
    create_symlinks

    echo ""
    success "All done! Restart your shell or run: source ~/.zshrc"
}

main "$@"

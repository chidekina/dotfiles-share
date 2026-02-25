#!/usr/bin/env bash
# install.sh — Dev environment setup
# Installs: eza, lazygit, btop, gh, fzf, fd, ripgrep, neovim
# Then appends shared aliases to ~/.aliases (sourced from ~/.zshrc or ~/.bashrc)
set -euo pipefail

OS="$(uname -s)"
ARCH="$(uname -m)"
ALIASES_FILE="$HOME/.aliases"

info()    { echo "  $*"; }
success() { echo "✓ $*"; }
warn()    { echo "⚠ $*"; }
die()     { echo "✗ $*" >&2; exit 1; }

# ── Package manager detection ─────────────────────────────────────────────────
if [[ "$OS" == "Darwin" ]]; then
  PKG="brew"
  command -v brew &>/dev/null || die "Homebrew not found. Install it first: https://brew.sh"
elif command -v apt-get &>/dev/null; then
  PKG="apt"
elif command -v dnf &>/dev/null; then
  PKG="dnf"
elif command -v pacman &>/dev/null; then
  PKG="pacman"
else
  die "Unsupported package manager. Install tools manually and re-run with --aliases-only."
fi

info "Detected OS: $OS | Package manager: $PKG"

# ── Install tools ─────────────────────────────────────────────────────────────
install_brew() {
  brew install eza lazygit btop gh fzf fd ripgrep neovim
}

install_apt() {
  sudo apt-get update -qq
  # eza
  if ! command -v eza &>/dev/null; then
    wget -qO /tmp/eza.tar.gz \
      "https://github.com/eza-community/eza/releases/latest/download/eza_${ARCH}-unknown-linux-gnu.tar.gz"
    sudo tar -xzf /tmp/eza.tar.gz -C /usr/local/bin eza
    rm /tmp/eza.tar.gz
    success "eza installed"
  else warn "eza already installed"; fi

  # lazygit
  if ! command -v lazygit &>/dev/null; then
    LG_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" \
      | grep '"tag_name"' | sed -E 's/.*"v([^"]+)".*/\1/')
    curl -sLo /tmp/lazygit.tar.gz \
      "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LG_VERSION}_Linux_x86_64.tar.gz"
    sudo tar -xzf /tmp/lazygit.tar.gz -C /usr/local/bin lazygit
    rm /tmp/lazygit.tar.gz
    success "lazygit installed"
  else warn "lazygit already installed"; fi

  # btop
  if ! command -v btop &>/dev/null; then
    sudo apt-get install -y btop 2>/dev/null || \
      warn "btop not in apt — install manually: https://github.com/aristocratos/btop"
  else warn "btop already installed"; fi

  # gh (GitHub CLI)
  if ! command -v gh &>/dev/null; then
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] \
      https://cli.github.com/packages stable main" \
      | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt-get update -qq && sudo apt-get install -y gh
    success "gh installed"
  else warn "gh already installed"; fi

  # fzf
  if ! command -v fzf &>/dev/null; then
    sudo apt-get install -y fzf
    success "fzf installed"
  else warn "fzf already installed"; fi

  # fd
  if ! command -v fd &>/dev/null; then
    sudo apt-get install -y fd-find && sudo ln -sf "$(which fdfind)" /usr/local/bin/fd
    success "fd installed"
  else warn "fd already installed"; fi

  # ripgrep
  if ! command -v rg &>/dev/null; then
    sudo apt-get install -y ripgrep
    success "ripgrep installed"
  else warn "ripgrep already installed"; fi

  # neovim
  if ! command -v nvim &>/dev/null; then
    sudo apt-get install -y neovim 2>/dev/null || \
      warn "neovim not in apt — install manually: https://github.com/neovim/neovim/releases"
  else warn "neovim already installed"; fi
}

install_dnf() {
  sudo dnf install -y eza lazygit btop gh fzf fd-find ripgrep neovim
}

install_pacman() {
  sudo pacman -Sy --noconfirm eza lazygit btop github-cli fzf fd ripgrep neovim
}

if [[ "${1:-}" != "--aliases-only" ]]; then
  echo ""
  echo "Installing tools..."
  case "$PKG" in
    brew)   install_brew ;;
    apt)    install_apt ;;
    dnf)    install_dnf ;;
    pacman) install_pacman ;;
  esac
fi

# ── Aliases ───────────────────────────────────────────────────────────────────
echo ""
echo "Setting up aliases in $ALIASES_FILE..."

ALIASES_BLOCK='
# ── Shared dev aliases ────────────────────────────────────────────────────────
# Git
alias gs="git status"
alias gp="git push"
alias gpl="git pull"
alias gl="git log --oneline -10"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gd="git diff"
alias ga="git add"
alias gaa="git add ."
alias gc="git commit"

# Docker
alias dc="docker compose"
alias dps="docker ps --format \"table {{.Names}}\t{{.Status}}\t{{.Ports}}\""
alias dls="docker container ls -a"

# Dev
alias pd="pnpm dev"
alias nrd="npm run dev"
alias ni="npm i"
alias bd="bun dev"

# Navigation
alias ..="cd .."
alias ...="cd ../.."

# Listing (eza)
alias ll="eza -la --icons --git"
alias la="eza -a --icons"
alias lt="eza --tree --level=2 --icons"
alias l="eza --icons"
alias cls="clear"

# TUI tools
alias lg="lazygit"
alias bt="btop"
alias ghd="gh dash"

# Fuzzy search (fzf + fd + ripgrep)
alias grep="rg"
alias find="fd"
alias ffile="nvim \$(fzf)"
alias fhist="history | fzf | awk \"{print \\\$2}\" | xargs -I {} eval {}"
alias fkill="ps aux | fzf | awk \"{print \\\$2}\" | xargs kill -9"
alias fgit="git log --oneline | fzf | awk \"{print \\\$1}\" | xargs git show"
'

# Check if block already present
if grep -q "Shared dev aliases" "$ALIASES_FILE" 2>/dev/null; then
  warn "Aliases already present in $ALIASES_FILE — skipping."
else
  echo "$ALIASES_BLOCK" >> "$ALIASES_FILE"
  success "Aliases written to $ALIASES_FILE"
fi

# ── Shell sourcing ────────────────────────────────────────────────────────────
SHELL_RC="$HOME/.zshrc"
[[ "$SHELL" == */bash ]] && SHELL_RC="$HOME/.bashrc"

if ! grep -q "source.*\.aliases" "$SHELL_RC" 2>/dev/null && \
   ! grep -q "\. .*\.aliases" "$SHELL_RC" 2>/dev/null; then
  echo '' >> "$SHELL_RC"
  echo '# Load shared aliases' >> "$SHELL_RC"
  echo '[[ -f ~/.aliases ]] && source ~/.aliases' >> "$SHELL_RC"
  success "Added source ~/.aliases to $SHELL_RC"
else
  warn "~/.aliases already sourced in $SHELL_RC"
fi

echo ""
echo "Done! Run: source $SHELL_RC"

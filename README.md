# dotfiles-share

Shared dev aliases + tooling setup script.

## What it installs

| Tool | Purpose |
|------|---------|
| `eza` | Modern `ls` replacement with icons and git info |
| `lazygit` | Terminal UI for git |
| `btop` | Resource monitor |
| `gh` | GitHub CLI |
| `fzf` | Fuzzy finder |
| `fd` | Fast `find` replacement |
| `ripgrep` | Fast `grep` replacement |
| `neovim` | Terminal editor |

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/hidekina/dotfiles-share/main/install.sh | bash
```

Or clone and run:

```bash
git clone https://github.com/hidekina/dotfiles-share
cd dotfiles-share
chmod +x install.sh
./install.sh
```

### Aliases only (skip tool installation):

```bash
./install.sh --aliases-only
```

## Supported platforms

- macOS (Homebrew)
- Ubuntu / Debian (apt)
- Fedora / RHEL (dnf)
- Arch Linux (pacman)

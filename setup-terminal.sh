#!/usr/bin/env bash
#
# Terminal Setup Script for macOS
#
# Run on a fresh Apple Silicon Mac to install terminal tools and shell config.
# Installs Homebrew, Node.js, Bun, uv, Fish, Starship, Atuin, direnv, 1Password, Docker, Ghostty, Neovim, and LazyVim.
#
# Usage:
#   ./setup-terminal.sh
#
# The script requires sudo on macOS for the initial Homebrew install,
# and may prompt again when adding Fish to `/etc/shells`
# and setting Fish as the default shell.
#

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}💻 Mac Setup${NC}"
echo ""

# Get the actual user (even if run with sudo)
ACTUAL_USER="${SUDO_USER:-$USER}"
ACTUAL_HOME=$(eval echo "~$ACTUAL_USER")

# =============================================================================
# Step 1: Homebrew
# =============================================================================

echo -e "${YELLOW}→ Installing Homebrew...${NC}"
echo -e "${YELLOW}  Homebrew needs administrator access on macOS. You may be prompted for your password.${NC}"
sudo -v
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Apple Silicon Homebrew location
BREW_BIN="/opt/homebrew/bin/brew"

if [ ! -x "$BREW_BIN" ]; then
  echo -e "${RED}✗ Homebrew was installed, but brew was not found in the expected macOS locations${NC}"
  exit 1
fi

# Add Homebrew to common macOS shell startup files
for shell_rc in "$ACTUAL_HOME/.zprofile" "$ACTUAL_HOME/.bash_profile"; do
  touch "$shell_rc"
  if ! grep -Fq "eval \"\$($BREW_BIN shellenv)\"" "$shell_rc"; then
    echo "eval \"\$($BREW_BIN shellenv)\"" >>"$shell_rc"
  fi
done

eval "$("$BREW_BIN" shellenv)"
echo -e "${GREEN}✓ Homebrew installed${NC}"

# =============================================================================
# Step 2: Node.js and CLI tools
# =============================================================================

echo -e "${YELLOW}→ Installing Node.js and CLI tools...${NC}"
brew install node gh fish starship bat neovim atuin uv direnv 1password-cli
brew install --cask 1password docker ghostty
echo -e "${GREEN}✓ Node.js and CLI tools installed${NC}"

# =============================================================================
# Step 3: LazyVim
# =============================================================================

echo -e "${YELLOW}→ Installing LazyVim starter config...${NC}"
rm -rf "$ACTUAL_HOME/.config/nvim"
git clone https://github.com/LazyVim/starter "$ACTUAL_HOME/.config/nvim"
rm -rf "$ACTUAL_HOME/.config/nvim/.git"
echo -e "${GREEN}✓ LazyVim starter installed${NC}"

# =============================================================================
# Step 4: Bun
# =============================================================================

echo -e "${YELLOW}→ Installing Bun...${NC}"
curl -fsSL https://bun.sh/install | bash
echo -e "${GREEN}✓ Bun installed${NC}"

# =============================================================================
# Step 5: Configure Fish shell
# =============================================================================

echo -e "${YELLOW}→ Configuring Fish shell...${NC}"

# Configure Fish
mkdir -p "$ACTUAL_HOME/.config/fish"
cat >"$ACTUAL_HOME/.config/fish/config.fish" <<'EOF'
# Homebrew
if test -x /opt/homebrew/bin/brew
  eval "$(/opt/homebrew/bin/brew shellenv)"
end

# Starship prompt
starship init fish | source

# Atuin shell history
atuin init fish | source

# 1Password CLI completions
op completion fish | source

# direnv
direnv hook fish | source

fish_vi_key_bindings
alias la="ls -al"
alias vim="nvim"
alias ga="git add ."
alias gpm="git pull origin main"
alias gci="git commit"
alias gcob="git checkout -b"
alias gco="git checkout"
alias gcom="git checkout main"
alias gpo="git push origin"
alias gplo="git pull origin"
alias gst="git status"
alias gstash="git stash"
alias gbr="git branch"
alias gmm="git merge main"
alias gbm="git rebase main"

set --export VISUAL vim

function __check_rvm --on-variable PWD --description 'Activate venv if any'
    if ls | grep venv >/dev/null
        echo activate venv
        source venv/bin/activate.fish
    end

    if ls -a | grep .venv >/dev/null
        echo activate venv
        source .venv/bin/activate.fish
    end
end

# Bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH
EOF

echo -e "${GREEN}✓ Fish configured${NC}"

# Configure Ghostty
mkdir -p "$ACTUAL_HOME/.config/ghostty"
cat >"$ACTUAL_HOME/.config/ghostty/config" <<'EOF'
shell-integration = fish
cursor-style = block
command = /opt/homebrew/bin/fish --login --interactive
font-size = 13
shell-integration-features = no-cursor
window-height = 36
window-width = 110
EOF

echo -e "${GREEN}✓ Ghostty configured${NC}"

# =============================================================================
# Step 6: Set Fish as default shell
# =============================================================================

echo -e "${YELLOW}→ Setting Fish as default shell...${NC}"
FISH_PATH="$(command -v fish)"

if [ -z "$FISH_PATH" ]; then
  echo -e "${RED}✗ Fish was installed, but the fish binary was not found${NC}"
  exit 1
fi

# Add fish to /etc/shells if not already there
if ! grep -q "$FISH_PATH" /etc/shells; then
  echo "$FISH_PATH" | sudo tee -a /etc/shells
fi

# Change default shell to fish
sudo chsh -s "$FISH_PATH" "$ACTUAL_USER"
echo -e "${GREEN}✓ Fish set as default shell${NC}"

# Set Fish theme (best effort)
fish -c "fish_config theme choose ayu" 2>/dev/null || true

# =============================================================================
# Done
# =============================================================================

echo ""
echo -e "${GREEN}✅ Mac base setup complete!${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Run 'fish_config theme choose ayu' if the Fish theme was not set automatically."
echo "  2. Run 'atuin register -u <username> -e <email>' or 'atuin login -u <username>' to sync shell history."
echo "  3. Open 1Password, sign in, enable CLI integration in Settings > Developer, then run 'op signin'."
echo "  4. Open Docker Desktop from Applications, accept the license, and let it finish first-run setup."
echo "  5. Open Ghostty from Applications and make it your default terminal if you want to use it daily."
echo "  6. Add 'working-directory = /path/to/your/projects' to ~/.config/ghostty/config."

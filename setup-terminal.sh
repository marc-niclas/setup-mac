#!/usr/bin/env bash
#
# VM Setup Script for Pal Gateway
#
# Run on a fresh Debian 12 VM after creation.
# Installs base dependencies (Node.js, Bun, Fish, etc.) - NOT openclaw.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/pal-bot/pal-workspace/main/scripts/setup-vm.sh | bash
#
# Or if repo is already cloned:
#   ./scripts/setup-vm.sh
#
# After this, run ./scripts/install-openclaw.sh to install openclaw.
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
# Step 3: Homebrew
# =============================================================================

echo -e "${YELLOW}→ Installing Homebrew...${NC}"
NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Add Homebrew to bash
echo >>"$ACTUAL_HOME/.bashrc"
echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"' >>"$ACTUAL_HOME/.bashrc"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"
echo -e "${GREEN}✓ Homebrew installed${NC}"

# =============================================================================
# Step 4: Node.js, Bun, and CLI tools
# =============================================================================

echo -e "${YELLOW}→ Installing Node.js and CLI tools...${NC}"
brew install node gh fish starship bat neovim
echo -e "${GREEN}✓ Node.js and CLI tools installed${NC}"

# =============================================================================
# Step 5: LazyVim
# =============================================================================

echo -e "${YELLOW}→ Installing LazyVim starter config...${NC}"
rm -rf "$ACTUAL_HOME/.config/nvim"
git clone https://github.com/LazyVim/starter "$ACTUAL_HOME/.config/nvim"
rm -rf "$ACTUAL_HOME/.config/nvim/.git"
echo -e "${GREEN}✓ LazyVim starter installed${NC}"

# =============================================================================
# Step 6: Bun
# =============================================================================

echo -e "${YELLOW}→ Installing Bun...${NC}"
curl -fsSL https://bun.sh/install | bash
echo -e "${GREEN}✓ Bun installed${NC}"

# =============================================================================
# Step 7: Configure Fish shell
# =============================================================================

echo -e "${YELLOW}→ Configuring Fish shell...${NC}"

# Configure Fish
mkdir -p "$ACTUAL_HOME/.config/fish"
cat >"$ACTUAL_HOME/.config/fish/config.fish" <<'EOF'
# Homebrew
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv fish)"

# Bun
set -x BUN_INSTALL "$HOME/.bun"
fish_add_path "$BUN_INSTALL/bin"

# Starship prompt
starship init fish | source
fish_vi_key_bindings
alias la="ls -al"
alias vim="nvim"
EOF

echo -e "${GREEN}✓ Fish configured${NC}"

# =============================================================================
# Step 8: Set Fish as default shell
# =============================================================================

echo -e "${YELLOW}→ Setting Fish as default shell...${NC}"
FISH_PATH="/home/linuxbrew/.linuxbrew/bin/fish"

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
echo -e "${YELLOW}Note: Run 'fish_config theme choose ayu' if theme wasn't set${NC}"

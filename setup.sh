#!/bin/bash
# Terminal config setup script
# Installs Tabby config, Zsh plugins, and Powerlevel10k

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Setting up terminal config..."

# Tabby config
echo "Copying Tabby config..."
mkdir -p ~/Library/Application\ Support/tabby
cp "$SCRIPT_DIR/tabby/config.yaml" ~/Library/Application\ Support/tabby/config.yaml

# Zsh plugins
echo "Installing zsh plugins..."
mkdir -p ~/.zsh/plugins ~/.zsh/themes

if [ ! -d ~/.zsh/themes/powerlevel10k ]; then
  echo "  Installing Powerlevel10k..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.zsh/themes/powerlevel10k
else
  echo "  Powerlevel10k already installed, skipping."
fi

if [ ! -d ~/.zsh/plugins/zsh-autosuggestions ]; then
  echo "  Installing zsh-autosuggestions..."
  git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/plugins/zsh-autosuggestions
else
  echo "  zsh-autosuggestions already installed, skipping."
fi

if [ ! -d ~/.zsh/plugins/zsh-syntax-highlighting ]; then
  echo "  Installing zsh-syntax-highlighting..."
  git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/plugins/zsh-syntax-highlighting
else
  echo "  zsh-syntax-highlighting already installed, skipping."
fi

# eza (ls replacement with folder icons and directory colors)
if ! command -v eza >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing eza..."
    brew install eza
  else
    echo "Note: Homebrew not found; install eza manually for icon-aware ls."
  fi
else
  echo "eza already installed, skipping."
fi

# Shell configs
echo "Copying shell configs..."
cp "$SCRIPT_DIR/zsh/.zshrc" ~/.zshrc
cp "$SCRIPT_DIR/zsh/.p10k.zsh" ~/.p10k.zsh

# Nerd Font
if ! fc-list 2>/dev/null | grep -qi "MesloLGS" && ! ls ~/Library/Fonts/MesloLGS* 2>/dev/null; then
  echo ""
  echo "Note: You'll need a Nerd Font for Powerlevel10k icons."
  echo "Install with: brew install --cask font-meslo-lg-nerd-font"
fi

echo ""
echo "Done! Restart your terminal to see changes."

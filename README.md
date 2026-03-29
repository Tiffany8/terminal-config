# terminal-config

My terminal setup: Tabby + Zsh + Powerlevel10k.

Blog post: [My terminal setup and why I landed on it](https://blog.tiffanyphd.dev/my-terminal-setup-and-why-i-landed-on-it)

## What's in here

```
tabby/
  config.yaml        # Tabby terminal emulator settings (colors, hotkeys)

zsh/
  .zshrc             # Zsh shell config (plugins, aliases, completions, auto-venv)
  .p10k.zsh          # Powerlevel10k prompt theme (Pure style, snazzy colors, 12h time)
```

## Setup on a new machine

Run the setup script or do it manually:

### Quick setup

```bash
./setup.sh
```

### Manual setup

1. Install Tabby from [tabby.sh](https://tabby.sh/)

2. Copy the Tabby config:
```bash
cp tabby/config.yaml ~/Library/Application\ Support/tabby/config.yaml
```

3. Install Powerlevel10k and plugins:
```bash
# Powerlevel10k
mkdir -p ~/.zsh/themes
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.zsh/themes/powerlevel10k

# zsh-autosuggestions
mkdir -p ~/.zsh/plugins
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/plugins/zsh-autosuggestions

# zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/plugins/zsh-syntax-highlighting
```

4. Copy the shell configs:
```bash
cp zsh/.zshrc ~/.zshrc
cp zsh/.p10k.zsh ~/.p10k.zsh
```

5. Install a Nerd Font (required for Powerlevel10k). I use MesloLGS NF:
```bash
brew install --cask font-meslo-lg-nerd-font
```

6. Restart your terminal.

## Notes

- `colorSchemeMode: auto` in the Tabby config follows your system light/dark setting
- `Ctrl-Space` is mapped as the global Tabby toggle (quake-style dropdown)
- The `.zshrc` includes an auto-venv hook that activates `.venv` when you enter a project directory
- The `pip` wrapper prevents installing packages outside a virtualenv
- Powerlevel10k is configured in Pure style with transient prompts

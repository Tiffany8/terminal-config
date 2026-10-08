# Homebrew — warn loudly if it's missing instead of failing silently
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "⚠️  Homebrew is missing (/opt/homebrew/bin/brew). Run: zsh ~/terminal-config/repair.sh"
fi

# Compiler: the macOS 27 SDK in Command Line Tools breaks the linker on macOS 26.
# Pin builds to the 26 SDK. REMOVE this after upgrading macOS or Command Line Tools.
[[ -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk ]] && \
  export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk

# pyenv (initialized once, in ~/.zshrc)
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"

alias super=~/.pyenv/versions/3.9.9/bin/super

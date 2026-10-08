#!/bin/zsh
# Read-only health check for shell / Homebrew / Codex / toolchain.
# Changes nothing. Writes a report to ~/terminal-config/doctor.log for Claude to read.

LOG=~/terminal-config/doctor.log
exec > "$LOG" 2>&1

s() { echo; echo "===== $1 ====="; }

s "system";            date; sw_vers; uname -m
s "shell files";       ls -l ~/.zshenv ~/.zprofile ~/.zshrc ~/.p10k.zsh
s ".zshenv contents";  cat ~/.zshenv 2>&1
s "PATH in a fresh login shell"
  zsh -lic 'print -l $path' 2>&1 | grep -v -E '^\s*$' | grep '^/'
s "homebrew dir";      ls -la /opt/homebrew 2>&1 | head -40
s "brew binary";       ls -l /opt/homebrew/bin/brew /opt/homebrew/Homebrew/bin/brew 2>&1
                       file /opt/homebrew/bin/brew 2>&1
s "brew version";      /opt/homebrew/bin/brew --version 2>&1
s "brew git state";    git -C /opt/homebrew status --short 2>&1 | head -20
                       git -C /opt/homebrew log -1 --format='%h %ci %s' 2>&1
s "Caskroom";          ls /opt/homebrew/Caskroom 2>&1
s "Cellar";            ls /opt/homebrew/Cellar 2>&1
s "bin links (dangling ones)"
  for f in /opt/homebrew/bin/*; do [[ -L $f && ! -e $f ]] && echo "DANGLING: $f -> $(readlink $f)"; done
s "codex";             ls -l /opt/homebrew/bin/codex 2>&1; ls -la /opt/homebrew/Caskroom/codex 2>&1
                       ls -laR ~/.codex/packages 2>&1 | head -40
s "pyenv";             ls -l /opt/homebrew/bin/pyenv 2>&1; ls ~/.pyenv/versions 2>&1; cat ~/.pyenv/version 2>&1
s "toolchain";         xcode-select -p; xcrun --show-sdk-path 2>&1
                       ls /Library/Developer/CommandLineTools/SDKs 2>&1
                       pkgutil --pkg-info=com.apple.pkg.CLTools_Executables 2>&1
                       echo 'int main(){return 0;}' | clang -x c - -o /tmp/cc_test 2>&1 && echo "compiler OK"
s "recent homebrew logs"; ls -lt ~/Library/Logs/Homebrew 2>&1 | head -10
s "repo status";       git -C ~/terminal-config status --short 2>&1

echo; echo "===== done ====="

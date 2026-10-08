#!/bin/zsh
# One-shot repair for today's Homebrew / Codex breakage.
# Safe to re-run. Output is shown on screen AND saved to ~/terminal-config/repair.log.

LOG=~/terminal-config/repair.log
exec > >(tee "$LOG") 2>&1
s() { echo; echo "===== $1 ====="; }

s "1. Restore Homebrew's own files (brew + brew.sh were deleted)"
git -C /opt/homebrew checkout -- . && echo "restored"
ls -l /opt/homebrew/bin/brew

s "2. Load brew into this shell"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew --version || { echo "brew still broken; stopping"; exit 1; }

s "3. Reinstall Codex (its binary is missing)"
brew reinstall --cask codex

s "4. Fix dangling links (node/npm, aws)"
for f in node awscli; do
  brew link --overwrite "$f" || brew reinstall "$f"
done

s "5. Any dangling links left?"
left=0
for f in /opt/homebrew/bin/*; do
  [[ -L $f && ! -e $f ]] && { echo "DANGLING: $f -> $(readlink $f)"; left=1; }
done
(( left )) || echo "none"

s "6. Check versions"
hash -r
codex --version; npm --version; aws --version; pyenv --version

s "7. Codex background-server files"
ls -l ~/.codex/packages/app-server-daemon/current/bin 2>&1

s "8. brew doctor (informational)"
brew doctor 2>&1 | head -40

s "9. Who manages this Mac? (to find what keeps undoing things)"
profiles status -type enrollment 2>&1
echo "-- /Library/LaunchDaemons";      ls /Library/LaunchDaemons 2>&1
echo "-- /Library/LaunchAgents";       ls /Library/LaunchAgents 2>&1
echo "-- ~/Library/LaunchAgents";      ls ~/Library/LaunchAgents 2>&1
echo "-- system extensions";           systemextensionsctl list 2>&1 | head -30
echo "-- CLT receipts";                pkgutil --pkgs | grep -i CLTools
ls -la /Library/Developer/CommandLineTools/SDKs /Library/Developer/CommandLineTools/SDKs-disabled 2>&1

echo; echo "===== done ====="

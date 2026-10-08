# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export PATH="$HOME/.local/bin:$PATH"
# Homebrew (adds bin + sbin and Homebrew's man/info paths).
# Checks both Apple Silicon and Intel locations; stays silent if brew isn't installed.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [[ -x $_brew ]] && eval "$($_brew shellenv)" && break
done
unset _brew

# ---- Performance ----
# Don't auto-load everything
autoload -Uz compinit
zmodload zsh/complist

# Cache completion for speed
if [[ ! -d ~/.zcompcache ]]; then
  mkdir ~/.zcompcache
fi
compinit -d ~/.zcompcache/zcompdump

# Reduce glob surprises
setopt EXTENDED_GLOB
setopt GLOB_DOTS


# ---- History ----
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt SHARE_HISTORY        # share across terminals
setopt HIST_IGNORE_DUPS    # no duplicates
setopt HIST_IGNORE_SPACE   # ignore commands starting with space
setopt HIST_VERIFY         # review before executing !cmd

# ---- Completion ----
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*'

zstyle ':completion:*' list-colors ''


# ---- Navigation ----
setopt AUTO_CD        # just type dir name
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS


# ---- Keybindings ----
bindkey -e                      # emacs style
bindkey '^R' history-incremental-search-backward


# ---- Aliases ----
# ls: eza gives folder icons + distinct directory colors (needs a Nerd Font in the terminal).
# Falls back to built-in ls with color and a trailing / on directories if eza isn't installed.
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -lah --icons --group-directories-first --git'
  alias la='eza -a --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons --git-ignore'
else
  export CLICOLOR=1
  alias ls='ls -F'
  alias ll='ls -lahF'
  alias la='ls -aF'
fi
alias gs='git status'
alias gd='git diff'
alias ..='cd ..'
alias rm='rm -i'



# ---- Autosuggestions ----
source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'


# ---- Syntax Highlighting ----
source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh


# ---- Prompt ----
autoload -Uz colors && colors

PROMPT='%{$fg[cyan]%}%n@%m%{$reset_color%} %{$fg[yellow]%}%~%{$reset_color%} %{$fg[green]%}${VENV_NAME}%{$reset_color%} %{$fg[magenta]%}${vcs_info_msg_0_}%{$reset_color%} %# '



source ~/.zsh/themes/powerlevel10k/powerlevel10k.zsh-theme

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh


# ---- Directory-local prompt ----
autoload -Uz vcs_info

setopt PROMPT_SUBST

precmd() {
  vcs_info

  if [[ -n "$VIRTUAL_ENV" ]]; then
      VENV_NAME="(${${VIRTUAL_ENV:t}})"
    else
      VENV_NAME=""
    fi
}

autoload -U add-zsh-hook

auto_venv() {
  if [[ -f .venv/bin/activate ]]; then
    if [[ "$VIRTUAL_ENV" != "$PWD/.venv" ]]; then
      source .venv/bin/activate
    fi
  elif [[ -n "$VIRTUAL_ENV" && "$PWD" != "$VIRTUAL_ENV:h" ]]; then
    deactivate 2>/dev/null
  fi
}

add-zsh-hook chpwd auto_venv

zstyle ':vcs_info:git:*' formats '(%b)'
zstyle ':vcs_info:*' enable git


pip() {
  if [[ -z "$VIRTUAL_ENV" ]]; then
    echo "⚠️  No virtualenv active"
    return 1
  fi
  command pip "$@"
}
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init -)"

# dotfiles: tw PATH
export PATH="$HOME/bin:$PATH"
[ -n "$BASH_VERSION" ] && [ -f "$HOME/.bash_aliases" ] && . "$HOME/.bash_aliases"

# ---- Codex: self-heal the background server ----
# When Homebrew upgrades Codex, the background-server copy in ~/.codex can go missing.
# Reinstall it automatically; if that fails, fall back to --no-daemon so codex always starts.
codex() {
  local daemon=~/.codex/packages/app-server-daemon/current/bin/codex
  if [[ ! -x $daemon ]]; then
    echo "codex: repairing background server…" >&2
    command codex app-server daemon start >/dev/null 2>&1
  fi
  if [[ -x $daemon ]]; then
    command codex "$@"
  else
    echo "codex: background server unavailable, running with --no-daemon" >&2
    command codex --no-daemon "$@"
  fi
}

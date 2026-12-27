# Shared by Linux and macOS. Rather than checking the OS, each optional tool is
# set up only if its file, directory or command exists on this machine.

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
# Anything that prints during startup below this block triggers a p10k warning.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Easy access to dotfiles
export dotfiles="$HOME/Documents/dotfiles"

# ---------------------------------------------------------------- PATH ------
# All plain PATH edits live here, ahead of the tool setup that depends on them.

# Drop duplicate PATH entries, e.g. from nested shells or ~/.profile
typeset -U path PATH

# Personal scripts (take priority over system commands)
[[ -d "$HOME/Documents/scripts" ]] && path=("$HOME/Documents/scripts" $path)

# pipx and other user-local binaries (appended: system commands win)
path+=("$HOME/.local/bin")

# pyenv. Only the location is set here; the oh-my-zsh pyenv plugin below runs
# `pyenv init`, so it is not repeated in this file.
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && path=("$PYENV_ROOT/bin" $path)
# Silences the plugin's advice to also run `pyenv init` from ~/.profile
ZSH_PYENV_QUIET=true

# fnm: where its own install script puts it (Homebrew installs are on PATH already)
for dir in "$HOME/.fnm" "$HOME/.local/share/fnm"; do
  [[ -d "$dir" ]] && path=("$dir" $path)
done
unset dir

# ---------------------------------------------------------------- Plugins ---

# Antigen: use whichever location exists (Homebrew or apt)
for antigen_script in /opt/homebrew/share/antigen/antigen.zsh /usr/share/zsh-antigen/antigen.zsh; do
  [[ -f "$antigen_script" ]] && break
done

# Skip plugins and theme, instead of erroring, if antigen isn't installed
if [[ -f "$antigen_script" ]]; then
  source "$antigen_script"
  antigen use oh-my-zsh
  antigen bundle colored-man-pages
  antigen bundle git
  antigen bundle pyenv
  antigen bundle srijanshetty/zsh-pip-completion
  antigen bundle supercrabtree/k
  antigen bundle valentinocossar/sublime
  antigen theme romkatv/powerlevel10k
  antigen apply
fi
unset antigen_script

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ---------------------------------------------------------------- Tools -----

# fnm (Node versions): switches version on cd, searching parent directories
if (( $+commands[fnm] )); then
  eval "$(fnm env --shell zsh --use-on-cd --version-file-strategy=recursive)"
fi

# pnpm: the default home differs between macOS and Linux. Must stay below fnm
# so a standalone pnpm wins over one installed inside fnm's Node. Newer versions
# keep commands in $PNPM_HOME/bin, older ones in $PNPM_HOME itself.
# (`pnpm setup` appends its own copy of this to ~/.zshrc; delete it if it does.)
for dir in "$HOME/Library/pnpm" "$HOME/.local/share/pnpm"; do
  if [[ -d "$dir" ]]; then
    export PNPM_HOME="$dir"
    path=("$PNPM_HOME/bin" "$PNPM_HOME" $path)
  fi
done
unset dir

# direnv: load per-directory .envrc files
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# Google Cloud SDK: PATH and completion (after antigen has set up completion)
for gcloud_inc in "$HOME/Documents/google-cloud-sdk/"{path,completion}.zsh.inc; do
  [[ -f "$gcloud_inc" ]] && source "$gcloud_inc"
done
unset gcloud_inc

# ---------------------------------------------------------------- Aliases ---

# ll: prefer GNU ls (`gls` from Homebrew coreutils on macOS, plain `ls` on Linux)
if (( $+commands[gls] )); then
  alias ll='gls -1F --group-directories-first --color'
elif command ls --group-directories-first / &>/dev/null; then
  alias ll='ls -1F --group-directories-first'
else
  alias ll='ls -1FG'  # macOS without coreutils
fi

# git
alias gs='git status .'
# Jump to the repo root. Quoted so paths with spaces work, and it stays put
# (instead of going to $HOME) when run outside a repo.
alias gret='cd "$(git rev-parse --show-toplevel)"'

# oh-my-zsh sets LESS=-R; unsetting it restores git's pager default, so output
# from commands like `git log` stays on screen after quitting
unset LESS

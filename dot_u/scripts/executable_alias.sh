#!/bin/bash

curr_dir=$(realpath "$(dirname "${BASH_SOURCE[0]}")")

#Init
alias sudo="sudo "
alias ~="z ~"
alias cd="z"
alias c="z"
alias e="echo"
alias v="nvim"
alias cm="chezmoi"
alias l="ls -alvFh --color=auto"
alias ll="l"
alias pc="pacman"
alias pr="paru"
alias g="git"
alias grep="grep --color=auto"
_penv() {
  echo $PATH | awk 'BEGIN { RS=":" } { print $0 }'
}
alias penv="_penv"
alias clc="wl-copy"
alias clp="wl-paste"
alias m="mise"

#Chezmoi
# Update dotfiles, then sync tools whose config changed in the pull.
_cmu() {
  local src before after
  src=$(chezmoi source-path) || return
  before=$(git -C "$src" rev-parse HEAD) || return
  chezmoi update "$@" || return
  after=$(git -C "$src" rev-parse HEAD)
  [[ "$before" == "$after" ]] && return 0
  _cm_sync "$(git -C "$src" diff --name-only "$before" "$after")"
}

# True if $2 is listed in $1 (newline-separated paths), or if $1 is empty.
_cm_changed() {
  [[ -z "$1" ]] || grep -qxF "$2" <<<"$1"
}

# Sync tools from dotfiles config. $1 = changed source paths; empty = sync all.
_cm_sync() {
  local changed="${1:-}"

  if _cm_changed "$changed" dot_config/mise/config.toml && command -v mise >/dev/null; then
    echo "cmu: mise install"
    mise install || echo "cmu: mise install failed" >&2
  fi
  if _cm_changed "$changed" dot_config/nvim/lazy-lock.json && command -v nvim >/dev/null; then
    echo "cmu: restoring Neovim plugins from lazy-lock.json"
    nvim --headless "+Lazy! restore" +qa || echo "cmu: Lazy restore failed" >&2
  fi
  if _cm_changed "$changed" dot_claude/settings.json &&
    command -v claude >/dev/null && command -v jq >/dev/null; then
    _cm_sync_claude_plugins
  fi
}

# Add marketplaces declared in settings.json, then install plugins enabled
# there but not yet installed.
_cm_sync_claude_plugins() {
  local known name src installed plugin
  known=$(claude plugin marketplace list --json | jq -r '.[].name') || return
  jq -r '.extraKnownMarketplaces // {} | to_entries[]
      | [.key, (.value.source | .repo // .url // .path)] | @tsv' ~/.claude/settings.json |
    while IFS=$'\t' read -r name src; do
      grep -qxF "$name" <<<"$known" && continue
      echo "cmu: adding Claude marketplace $name ($src)"
      claude plugin marketplace add "$src" </dev/null || echo "cmu: failed to add marketplace $name" >&2
    done
  installed=$(claude plugin list --json | jq -r '.[].id') || return
  jq -r '.enabledPlugins // {} | to_entries[] | select(.value) | .key' ~/.claude/settings.json |
    while read -r plugin; do
      grep -qxF "$plugin" <<<"$installed" && continue
      echo "cmu: installing Claude plugin $plugin"
      claude plugin install "$plugin" </dev/null || echo "cmu: failed to install $plugin" >&2
    done
}

alias cmu="_cmu"
alias cmsync="_cm_sync" # full sync: new machine, or retry after a failed step
alias cma="cm add"
alias cmar="cm re-add"
alias cmcd="z \$(cm source-path)"
_cmp() {
  cmcd
  if ! git diff --quiet || ! git diff --cached --quiet; then
    g add . && g commit && g push
  fi
  z - || return
}
alias cmp="_cmp"
alias cmst="cmcd && g status && z -"

#Git
alias ga="g add"
alias gaa="g add ."
alias gc="g commit"
alias gac="ga && gc"
alias gca="g commit --amend"
alias gcm="g commit -m"
alias gch="g checkout"
alias gchb="g checkout -b"
alias gcl="g clone"
alias gp="g push"
alias gpf="g push --force"
alias gpu="g push -u origin"
alias gpl="g pull"
alias gr="g rebase -i"
alias gst="g status"
alias gfa="g fetch --all"

#CD
alias dow="z ~/Downloads"
alias prj="z ~/Projects"
alias hmlb="z ~/Projects/homelab/"
alias conf="z ~/.config"
alias uhm="z ~/.u"
alias uscr="z ~/.u/scripts"
alias ubin="z ~/.u/bin"

#Edit
alias eal="v $curr_dir/alias.sh"
alias eev="v $curr_dir/env.sh"
alias emn="v $curr_dir/main.sh"
alias erc="v ~/.bashrc"
alias epr="v ~/.bash_profile"
alias evr="v ~/.vimrc"
alias esw="v ~/.config/sway/config"
alias etd="v ~/.u/TODO.md"

#Execute
alias esh="exec bash"
alias sht="shutdown 0"
alias sus="systemctl suspend"
alias reb="reboot"

#Copy Paste
alias xc="xclip -selection clipboard"
alias xv="xclip -o -selection clipboard"

#WIFI
alias wifilist="nmcli device wifi list"
wificonup() {
  nmcli con up "$1"
}
wificonmod() {
  nmcli con modify "$1" connection.interface-name "$2"
}

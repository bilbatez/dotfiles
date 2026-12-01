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
alias cmu="cm update"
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

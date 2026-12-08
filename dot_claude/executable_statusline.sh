#!/usr/bin/env bash
# Status line: [caveman mode] model | dir (branch) | ctx % | 5h % | 7d % | session cost
in=$(cat)
command -v jq >/dev/null || { echo "claude"; exit 0; }
model=$(jq -r '.model.display_name // .model.id // "?"' <<<"$in")
cwd=$(jq -r '.workspace.current_dir // .cwd // "."' <<<"$in")
pct=$(jq -r '.context_window.used_percentage // empty' <<<"$in")
if [ -z "$pct" ]; then
  pct=$(jq -r '(.context_window.current_usage // {}) as $u
    | (($u.input_tokens//0)+($u.cache_read_input_tokens//0)+($u.cache_creation_input_tokens//0)) as $t
    | (.context_window.context_window_size // 0) as $s
    | if $s>0 and $t>0 then ($t*100/$s|floor) else empty end' <<<"$in")
fi
cost=$(jq -r '.cost.total_cost_usd // empty' <<<"$in")
# Plan rate limits: present only for claude.ai subscribers, after the first response.
five=$(jq -r '.rate_limits.five_hour.used_percentage // empty' <<<"$in")
week=$(jq -r '.rate_limits.seven_day.used_percentage // empty' <<<"$in")

# Caveman mode badge (JuliusBrussee/caveman plugin). Same rules as its own
# caveman-statusline.sh: per-session mode file, else the legacy mirror; refuse
# symlinks; keep only [a-z0-9-] so file contents can't inject escapes.
caveman_badge() {
  local cfg="${CLAUDE_CONFIG_DIR:-$HOME/.claude}" sid flag mode
  sid=$(jq -r '.session_id // empty' <<<"$in")
  [[ "$sid" =~ ^[A-Za-z0-9_-]{1,128}$ ]] || sid=""
  flag="$cfg/.caveman-active"
  [ -n "$sid" ] && [ -f "$cfg/.caveman-sessions/$sid.mode" ] && flag="$cfg/.caveman-sessions/$sid.mode"
  [ -L "$flag" ] || [ ! -f "$flag" ] && return
  mode=$(head -c 64 "$flag" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9-')
  case "$mode" in
    caveman | lite | full) mode=CAVEMAN ;;
    ultracave | ultra) mode=ULTRACAVE ;;
    megacave | wenyan*) mode=MEGACAVE ;;
    commit | review | compress) mode="CAVEMAN:$(tr "[:lower:]" "[:upper:]" <<<"$mode")" ;; # no ${^^}: macOS bash 3.2
    *) return ;;
  esac
  printf '\033[38;5;172m[%s]\033[0m ' "$mode"
}

branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
out="$(caveman_badge)$model | ${cwd##*/}"
[ -n "$branch" ] && out+=" ($branch)"
[ -n "$pct" ] && out+=" | ctx ${pct%.*}%"
[ -n "$five" ] && out+=" | 5h ${five%.*}%"
[ -n "$week" ] && out+=" | 7d ${week%.*}%"
[ -n "$cost" ] && out+=$(printf ' | $%.2f' "$cost")
echo "$out"

#!/usr/bin/env bash
# Status line: model | dir (branch) | ctx % | session cost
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
branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
out="$model | ${cwd##*/}"
[ -n "$branch" ] && out+=" ($branch)"
[ -n "$pct" ] && out+=" | ctx ${pct%.*}%"
[ -n "$cost" ] && out+=$(printf ' | $%.2f' "$cost")
echo "$out"

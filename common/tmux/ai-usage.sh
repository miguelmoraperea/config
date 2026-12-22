#!/usr/bin/env bash
# Prints today's AI proxy spend for the tmux status bar, e.g. "AI $71 · P $3.78/$300".
# Reads a cached line and refreshes it in the background at most once per REFRESH_SECONDS.

set -u

command -v mint >/dev/null 2>&1 || exit 0

REFRESH_SECONDS=60
CACHE="${TMPDIR:-/tmp}/tmux-ai-usage"
LINE_FILE="$CACHE.line"
ATTEMPT_FILE="$CACHE.attempt"
LOCK_DIR="$CACHE.lock"

render() {
  local values total premium warning block color
  values=$(
    curl -fsS -m 10 \
      -H "Authorization: Bearer $(mint token ai-proxy 2>/dev/null)" \
      https://proxy.shopify.ai/apis/proxy/v1/usage.json |
      jq -r '[.totals.today_cost, .premium_totals.today_cost,
              .premium_daily_warning_threshold_usd, .premium_daily_block_threshold_usd] | @tsv'
  ) || return 1
  read -r total premium warning block <<<"$values"

  color="default"
  if awk -v p="$premium" -v b="$block" 'BEGIN { exit !(p >= 0.9 * b) }'; then
    color="#c94f6d"
  elif awk -v p="$premium" -v w="$warning" 'BEGIN { exit !(p >= w) }'; then
    color="#dbc074"
  fi

  printf 'AI $%.0f · #[fg=%s]P $%.2f/$%.0f#[default]\n' "$total" "$color" "$premium" "$block"
}

refresh() {
  mkdir "$LOCK_DIR" 2>/dev/null || return
  touch "$ATTEMPT_FILE"
  local line
  if line=$(render); then
    printf '%s\n' "$line" >"$LINE_FILE.tmp" && mv "$LINE_FILE.tmp" "$LINE_FILE"
  fi
  rmdir "$LOCK_DIR"
}

age_seconds() {
  [ -e "$1" ] || { echo 999999; return; }
  echo $(( $(date +%s) - $(stat -f %m "$1") ))
}

if [ "$(age_seconds "$ATTEMPT_FILE")" -ge "$REFRESH_SECONDS" ]; then
  # A crashed refresh can leave the lock behind; clear it once it is clearly stale.
  [ "$(age_seconds "$LOCK_DIR")" -ge 120 ] && rmdir "$LOCK_DIR" 2>/dev/null
  refresh </dev/null >/dev/null 2>&1 &
fi

[ -f "$LINE_FILE" ] && cat "$LINE_FILE"

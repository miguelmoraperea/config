#!/bin/sh
# Edit tmux window bookmarks (@harpoon) in an nvim popup. The line number is the slot.
set -eu

list=$(mktemp -t tmux-harpoon)
choice="$list.choice"
trap 'rm -f "$list" "$choice"' EXIT

tmux list-windows -a -f '#{@harpoon}' -F '#{@harpoon} #{window_id}  #{?#{@agent},#{@agent} ,   }#{session_name} / #{window_name}' |
  sort -n | cut -d' ' -f2- >"$list"

HARPOON_CHOICE="$choice" nvim --clean -n \
  --cmd 'set runtimepath^=~/.local/share/nvim/lazy/nightfox.nvim' \
  -c "source $(dirname "$0")/harpoon.lua" "$list"

for id in $(tmux list-windows -a -f '#{@harpoon}' -F '#{window_id}'); do
  tmux set-option -wu -t "$id" @harpoon
done
slot=0
for id in $(grep -oE '^@[0-9]+' "$list" | awk '!seen[$0]++'); do
  if tmux set-option -w -t "$id" @harpoon "$((slot + 1))" 2>/dev/null; then
    slot=$((slot + 1))
  fi
done

if [ -s "$choice" ]; then
  tmux switch-client -t "$(cat "$choice")"
fi

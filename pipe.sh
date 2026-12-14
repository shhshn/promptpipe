#!/usr/bin/env bash
dir=$(cd "$(dirname "$0")" && pwd)
target=${*:-https://claude.ai/new}
set --
[ -n "$EDITOR" ] && set -- "$@" -e "EDITOR=$EDITOR"
[ -n "$SELECTOR" ] && set -- "$@" -e "SELECTOR=$SELECTOR"
tmux new-window "$@" -n promptpipe "sh '$dir/editor.sh'"
case $target in
  *://*|localhost:*)
    tmux split-window -v -b "PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser open '$target'"
    tmux set -p @browser 1 ;;
  *)
    tmux split-window -v -b "$target" ;;
esac
tmux resize-pane -t '{bottom}' -y "${HEIGHT:-20%}"
(sleep 3; tmux select-pane -t '{bottom}') &

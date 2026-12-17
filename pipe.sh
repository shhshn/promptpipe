#!/usr/bin/env bash
dir=$(cd "$(dirname "$0")" && pwd)
target=${*:-${URL:-https://claude.ai/code}}
case $target in
  *://*|localhost:*) browser=1 ;;
  *) browser= ;;
esac
if [ -n "$TMUX" ]; then
  set --
  [ -n "$EDITOR" ] && set -- "$@" -e "EDITOR=$EDITOR"
  [ -n "$SELECTOR" ] && set -- "$@" -e "SELECTOR=$SELECTOR"
  tmux new-window "$@" -n promptpipe "sh '$dir/editor.sh'"
  if [ -n "$browser" ]; then
    tmux split-window -v -b "PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser open '$target'"
    tmux set -p @browser 1
  else
    tmux split-window -v -b "$target"
  fi
  tmux resize-pane -t '{bottom}' -y "${HEIGHT:-20%}"
  (sleep 3; tmux select-pane -t '{bottom}') &
elif [ -n "$REX_BLOCK" ]; then
  rex=${REX_BIN_DIR:+$REX_BIN_DIR/}rex
  height=${HEIGHT:-20%}
  case $height in
    *%) ratio=$((100 - ${height%\%})) ;;
    *) ratio=80 ;;
  esac
  if [ -n "$browser" ]; then
    agent=$("$rex" split --block "$REX_BLOCK" --split above --ratio "$ratio" -- env PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser open "$target")
  else
    agent=$("$rex" split --block "$REX_BLOCK" --split above --ratio "$ratio" -- sh -c "cd '$PWD' && exec $target")
  fi
  "$rex" focus "$REX_BLOCK"
  AGENT_BLOCK=$agent BROWSER=$browser sh "$dir/editor.sh"
else
  echo "promptpipe: run it inside tmux or Rex" >&2
  exit 1
fi

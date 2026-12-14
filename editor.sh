#!/usr/bin/env bash
export PIXEL_SKIP_GRAPHICS_CHECK=1 # (terminal-browser#353)
sel=${SELECTOR:-'div.ProseMirror[contenteditable="true"], textarea[data-testid="stChatInputTextArea"]'}
edit() {
  if [ -n "$EDITOR" ]; then $EDITOR "$1"
  elif command -v emacsclient >/dev/null; then emacsclient -t -a '' "$1"
  else vi "$1"; fi
}
send() {
  if [ -n "$(tmux display -p -t '{top}' '#{@browser}')" ]; then
    terminal-browser action -- fill "$sel" "$(cat "$1")" &&
    terminal-browser action -- press Enter
  else
    printf %s "$(cat "$1")" | tmux load-buffer -b promptpipe - &&
    tmux paste-buffer -p -d -b promptpipe -t '{top}' &&
    sleep 0.2 && tmux send-keys -t '{top}' Enter
  fi
}
f=$(mktemp)
while :; do
  edit "$f"
  [ -s "$f" ] || break
  send "$f" && : > "$f" ||
  { echo "send failed (press Enter to retry in the editor)"; read _; }
done

#!/usr/bin/env bash
export PIXEL_SKIP_GRAPHICS_CHECK=1 # (terminal-browser#353)
sel=${SELECTOR:-'div.ProseMirror[contenteditable="true"], textarea[data-testid="stChatInputTextArea"]'}
edit() {
  if [ -n "$EDITOR" ]; then $EDITOR "$1"
  elif command -v emacsclient >/dev/null; then emacsclient -t -a '' "$1"
  else vi "$1"; fi
}
rex=${REX_BIN_DIR:+$REX_BIN_DIR/}rex
is_browser() {
  if [ -n "$AGENT_BLOCK" ]; then [ -n "$BROWSER" ]
  else [ -n "$(tmux display -p -t '{top}' '#{@browser}')" ]; fi
}
paste_prompt() {
  if [ -n "$AGENT_BLOCK" ]; then
    printf '\033[200~%s\033[201~' "$(cat "$1")" | "$rex" send --block "$AGENT_BLOCK" &&
    sleep 0.2 && printf '\r' | "$rex" send --block "$AGENT_BLOCK"
  else
    printf %s "$(cat "$1")" | tmux load-buffer -b promptpipe - &&
    tmux paste-buffer -p -d -b promptpipe -t '{top}' &&
    sleep 0.2 && tmux send-keys -t '{top}' Enter
  fi
}
send() {
  if is_browser; then
    terminal-browser action -- fill "$sel" "$(cat "$1")" &&
    terminal-browser action -- press Enter
  else
    paste_prompt "$1"
  fi
}
f=$(mktemp)
while :; do
  edit "$f"
  [ -s "$f" ] || break
  send "$f" && : > "$f" ||
  { echo "send failed (press Enter to retry in the editor)"; read _; }
done

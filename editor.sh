#!/usr/bin/env bash
export PIXEL_SKIP_GRAPHICS_CHECK=1 # (terminal-browser#353)
sel=${SELECTOR:-'div.ProseMirror[contenteditable="true"], textarea[data-testid="stChatInputTextArea"]'}
edit() {
  if [ -n "$EDITOR" ]; then $EDITOR "$1"
  elif command -v emacsclient >/dev/null; then emacsclient -t -a '' "$1"
  else vi "$1"; fi
}
f=$(mktemp)
while :; do
  edit "$f"
  [ -s "$f" ] || break
  terminal-browser action -- fill "$sel" "$(cat "$f")" &&
  terminal-browser action -- press Enter && : > "$f" ||
  { echo "send failed (press Enter to retry in the editor)"; read _; }
done

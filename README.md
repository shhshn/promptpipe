# promptpipe

Beautifully rendered AI chat in your terminal, typed from your own editor.

<img src="screenshot.png" alt="promptpipe" width="600">

## Requirements

- [terminal-browser](https://github.com/zenbu-labs/terminal-browser)
- [tmux](https://github.com/tmux/tmux)
- A terminal emulator with Kitty graphics support (e.g. [Ghostty](https://ghostty.org))
- [jq](https://jqlang.org) (optional, for copying with `M-w`)

```sh
brew install terminal-browser tmux
```

Blank browser in Ghostty + tmux? Add this to your shell config ([terminal-browser#353](https://github.com/zenbu-labs/terminal-browser/issues/353)):

```sh
alias terminal-browser='PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser'
```

Works with any terminal editor and any agent, via both browser and terminal. Examples here use Emacs and Claude Code on the web.

## Quick start

Inside tmux:

```sh
git clone https://github.com/shhshn/promptpipe
sh promptpipe/pipe.sh                          # Claude Code on the web
sh promptpipe/pipe.sh claude                   # Claude Code CLI, or any terminal agent
sh promptpipe/pipe.sh http://localhost:8501    # Aider in the browser (after: aider --gui) or any Streamlit chat app
gent
```

The agent opens on top and your editor below (`$EDITOR`, else Emacs or Vim).

Write a prompt, then save and close the file to send it. Close an empty file to quit.

Terminal agents start in the folder you run it from, e.g. `cd myproject && sh ~/promptpipe/pipe.sh claude`.

## Customization

Set these environment variables in front of the command, e.g. `EDITOR=vim sh promptpipe/pipe.sh`, or export them in your shell config.

- `EDITOR`: your editor (default: Emacs if installed, else Vim), e.g. `EDITOR=vim`. It must stay open until you close the file.
- `URL`: the page opened when no argument is given (default: `https://claude.ai/new`), e.g. `URL=https://claude.ai/code`.
- `HEIGHT`: the editor pane's height (default: `20%`). Use a percentage like `30%`, or a number of lines like `8`.
- `SELECTOR`: the page's chat input box (default: Claude and Aider). For other sites, find it with `terminal-browser action -- snapshot -i` (e.g. `textbox "Say something" [ref=e18]`), then `terminal-browser action -- get attr @e18 data-testid` (or `class`), and pass it in: `SELECTOR='textarea[data-testid="stChatInputTextArea"]'`.

## Copying from the browser

Select text in the browser, then right-click and choose Copy, or use the page's own copy buttons. For this to reach your clipboard, add to `~/.tmux.conf`:

```tmux
set -g set-clipboard on
```

Optional: copy the selection with `M-w`, like everywhere else in Emacs and tmux (needs jq; on Linux, replace `pbcopy` with `wl-copy` or `xclip -selection clipboard`):

```tmux
bind -n M-w if -F '#{@browser}' {
  run-shell "TMUX_PANE=#{pane_id} PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser action -- eval 'getSelection().toString()' | jq -j . | pbcopy"
} {
  send-keys M-w
}
```

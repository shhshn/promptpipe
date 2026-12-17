# promptpipe

Beautifully rendered AI chat in your terminal, typed from your own editor.

<img src="screenshot.png" alt="promptpipe" width="600">

## Install

- [terminal-browser](https://github.com/zenbu-labs/terminal-browser)
- [tmux](https://github.com/tmux/tmux) with a terminal emulator that supports Kitty graphics (e.g. [Ghostty](https://ghostty.org)), or [Rex](https://www.superlogical.com/rex), which replaces both
- [jq](https://jqlang.org) (optional, for copying with `M-w`)

```sh
brew install terminal-browser tmux
git clone https://github.com/shhshn/promptpipe ~/promptpipe
```

With Rex, install it instead of tmux: `brew install --cask rex-app` ([Homebrew](https://formulae.brew.sh/cask/rex-app)).

Blank browser in Ghostty + tmux? Update terminal-browser with `brew upgrade terminal-browser`. On older versions, add this to your shell config ([terminal-browser#353](https://github.com/zenbu-labs/terminal-browser/issues/353)):

```sh
alias terminal-browser='PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser'
```

Works with any terminal editor and any agent, via both browser and terminal. Examples here use Emacs and Claude Code on the web.

## Quick start

Inside tmux or Rex:

```sh
sh ~/promptpipe/pipe.sh                          # Claude Code on the web
sh ~/promptpipe/pipe.sh claude                   # Claude Code CLI, or any terminal agent
sh ~/promptpipe/pipe.sh http://localhost:8501    # Aider in the browser (after: aider --gui) or any Streamlit chat app
```

The agent opens on top and your editor below (`$EDITOR`, else Emacs or Vim).

Write a prompt, then save and close the file to send it. Close an empty file to quit.

Terminal agents start in the folder you run it from, e.g. `cd myproject && sh ~/promptpipe/pipe.sh claude`.

## Customization

Set these environment variables in front of the command, e.g. `EDITOR=vim sh ~/promptpipe/pipe.sh`, or export them in your shell config.

- `EDITOR`: your editor (default: Emacs if installed, else Vim), e.g. `EDITOR=vim`. It must stay open until you close the file.
- `URL`: the page opened when no argument is given (default: `https://claude.ai/code`), e.g. `URL=https://claude.ai/new` for Claude Chat.
- `HEIGHT`: the editor pane's height (default: `20%`). Use a percentage like `30%`, or a number of lines like `8`.
- `SELECTOR`: the page's chat input box (default: Claude and Aider). For other sites, find it with `terminal-browser action -- snapshot -i` (e.g. `textbox "Say something" [ref=e18]`), then `terminal-browser action -- get attr @e18 data-testid` (or `class`), and pass it in: `SELECTOR='textarea[data-testid="stChatInputTextArea"]'`.

To stop the browser glowing on each send, turn off terminal-browser's agent indicators:

```sh
terminal-browser config set agent.glow off
terminal-browser config set window.border off
```

## Copying from the browser

Select text in the browser, then right-click and choose Copy, or use the page's own copy buttons. With tmux, add this to `~/.tmux.conf` so it reaches your clipboard:

```tmux
set -g set-clipboard on
```

Optional, with tmux: copy the selection with `M-w`, like everywhere else in Emacs and tmux (needs jq; on Linux, replace `pbcopy` with `wl-copy` or `xclip -selection clipboard`):

```tmux
bind -n M-w if -F '#{@browser}' {
  run-shell "TMUX_PANE=#{pane_id} PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser action -- eval 'getSelection().toString()' | jq -j . | pbcopy"
} {
  send-keys M-w
}
```

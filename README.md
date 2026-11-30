# promptpipe

Beautifully rendered AI chat in your terminal, typed from your own editor.

<img src="screenshot.png" alt="promptpipe" width="600">

## Requirements

- [terminal-browser](https://github.com/zenbu-labs/terminal-browser)
- [tmux](https://github.com/tmux/tmux)
- A terminal emulator with Kitty graphics support (e.g. [Ghostty](https://ghostty.org))

```sh
brew install terminal-browser tmux
```

Blank browser in Ghostty + tmux? Add this to your shell config ([terminal-browser#353](https://github.com/zenbu-labs/terminal-browser/issues/353)):

```sh
alias terminal-browser='PIXEL_SKIP_GRAPHICS_CHECK=1 terminal-browser'
```

Works with any terminal editor and any agent web UI. Examples here use Emacs and Claude.

## Quick start

Inside tmux:

```sh
git clone https://github.com/shhshn/promptpipe
sh promptpipe/pipe.sh                          # Claude
sh promptpipe/pipe.sh http://localhost:8501    # Aider (after: aider --gui) or any Streamlit chat app
```

The agent opens on top and your editor below (`$EDITOR`, else Emacs or Vim).

Write a prompt, then save and close the file to send it. Close an empty file to quit.

## Customization

Set these environment variables in front of the command, e.g. `EDITOR=vim sh promptpipe/pipe.sh`, or export them in your shell config.

- `EDITOR`: your editor (default: Emacs if installed, else Vim), e.g. `EDITOR=vim`. It must stay open until you close the file.
- `HEIGHT`: the editor pane's height (default: `20%`). Use a percentage like `30%`, or a number of lines like `8`.
- `SELECTOR`: the page's chat input box (default: Claude and Aider). For other sites, find it with `terminal-browser action -- snapshot -i` (e.g. `textbox "Say something" [ref=e18]`), then `terminal-browser action -- get attr @e18 data-testid` (or `class`), and pass it in: `SELECTOR='textarea[data-testid="stChatInputTextArea"]'`.

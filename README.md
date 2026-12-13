# superwhisper-x11

Tap F9, talk, tap F9 again, and your words get pasted where your cursor is.

[Superwhisper](https://superwhisper.com/linux) on Linux needs Wayland for its hotkey, pasting and recording
pill. I'm on Linux Mint Cinnamon, which runs X11, so these two small scripts fill in those three things.
Superwhisper still does all the listening and transcribing.

This is unofficial. I'm not affiliated with Superwhisper, and they don't support it.

## Install

1. Install Superwhisper:
   ```
   curl -fsSL https://tux.superwhisper.com/install.sh | sh
   ```
2. Install two little tools:
   ```
   sudo apt install -y xdotool xclip
   ```
3. Get this and run the installer:
   ```
   git clone https://github.com/gavinsevastian/superwhisper-x11
   cd superwhisper-x11
   ./install.sh
   ```

Then open a text editor and try it.

The installer copies the two scripts to `~/.local/bin`, binds F9, and makes Superwhisper start when you log
in (Cinnamon on X11 doesn't do that on its own). It's safe to run again.

## What you get

- **F9** starts and stops. Holding the key counts as one tap.
- The text is pasted into whichever window has focus when it's ready (Ctrl+Shift+V in terminals), and then
  your old clipboard comes back.
- A small pill in the bottom right: a breathing dot while it listens, a spinner while it transcribes. It goes
  light or dark so you can always see it.
- A notification if something goes wrong.

## Good to know

- I've only tested it on my laptop: Mint 22.3, Cinnamon, Superwhisper 1.4.1. A Superwhisper update could
  break it.
- Your text goes through the clipboard, so a clipboard history app will keep a copy. Only copied *text* comes
  back afterwards: if you had an image copied, it's gone.
- Pasting probably won't work in xterm, urxvt or st, or in terminals built into editors like VS Code. Your
  words are still in Superwhisper's history.
- The pill reads a few screen pixels next to itself to pick light or dark. Nothing is saved. It uses about 5%
  of one CPU core while it's showing.
- Different key: Keyboard → Shortcuts → Custom Shortcuts.
- No pill: turn off Recording indicator in Superwhisper's settings.
- If Superwhisper starts supporting X11 itself, uninstall this so you don't get everything pasted twice.

## If it stops working

- Look at `~/.cache/superwhisper-x11-toggle.log` (what happened, never what you said) and
  `~/.cache/superwhisper-x11-pill.log`.
- Run `superwhisper doctor`.
- "No speech detected" means Superwhisper got no audio. Check which mic it's using.

## Uninstall

```
rm ~/.local/bin/superwhisper-x11-{toggle,pill}
```

Then remove the shortcut under Keyboard → Shortcuts → Custom Shortcuts. If you don't want Superwhisper
starting at login either, delete `~/.config/autostart/superwhisper-start.desktop`.

## License

[MIT](LICENSE). Use it however you like, no promises.

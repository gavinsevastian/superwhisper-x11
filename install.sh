#!/bin/bash
# Installs superwhisper-x11: copies both scripts to ~/.local/bin, makes Superwhisper start at
# login, and binds F9 in Cinnamon to the toggle. Safe to run again (it reuses its own shortcut).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin"

if [ ! -x "$bin/superwhisper" ] && ! command -v superwhisper >/dev/null; then
  echo "Superwhisper isn't installed. Install it first, then run this again:"
  echo "  curl -fsSL https://tux.superwhisper.com/install.sh | sh"
  exit 1
fi

missing=()
for tool in xdotool xclip xprop; do command -v "$tool" >/dev/null || missing+=("$tool"); done
/usr/bin/python3 -c "import gi; gi.require_version('Gtk', '3.0'); gi.require_foreign('cairo')" 2>/dev/null || missing+=(python-gtk)
if [ ${#missing[@]} -gt 0 ]; then
  echo "Missing: ${missing[*]}. Run this in your terminal, then run install.sh again:"
  echo "  sudo apt install -y xdotool xclip x11-utils python3-gi python3-gi-cairo gir1.2-gtk-3.0"
  exit 1
fi

install -Dm755 "$here/superwhisper-x11-toggle" "$bin/superwhisper-x11-toggle"
install -Dm755 "$here/superwhisper-x11-pill" "$bin/superwhisper-x11-pill"
echo "Installed superwhisper-x11-toggle and superwhisper-x11-pill in $bin"
# Superwhisper's own service is WantedBy=graphical-session.target, which Cinnamon's X11 session never starts,
# so after a reboot it wouldn't run. Start it at login with an autostart entry instead (delete the file to undo).
if ! systemctl --user -q is-active graphical-session.target; then
  mkdir -p "$HOME/.config/autostart"
  cat >"$HOME/.config/autostart/superwhisper-start.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Superwhisper (start at login)
Comment=superwhisper.service is WantedBy graphical-session.target, which Cinnamon's X11 session never starts, so it is started at login here. Added by superwhisper-x11/install.sh; delete this file to undo.
Exec=systemctl --user start superwhisper.service
X-GNOME-Autostart-enabled=true
NoDisplay=true
DESKTOP
  systemctl --user start superwhisper.service 2>/dev/null || true
  echo "Superwhisper now starts at login (~/.config/autostart/superwhisper-start.desktop)."
fi

if [ "${XDG_SESSION_TYPE:-}" != x11 ]; then
  echo "Note: this session isn't X11 (${XDG_SESSION_TYPE:-unknown}). On Wayland GNOME/KDE, Superwhisper does all this itself."
fi
case "${XDG_CURRENT_DESKTOP:-}" in
  *Cinnamon*) ;;
  *) echo "Not Cinnamon: bind a key to $bin/superwhisper-x11-toggle in your desktop's keyboard settings."; exit 0 ;;
esac

/usr/bin/python3 - "$bin/superwhisper-x11-toggle" <<'EOF'
import ast, subprocess, sys
command = sys.argv[1]
schema = 'org.cinnamon.desktop.keybindings'

def get(*args):
    return subprocess.run(['gsettings', 'get', *args], capture_output=True, text=True, check=True).stdout.strip()

def put(*args):
    subprocess.run(['gsettings', 'set', *args], check=True)

def slot_key(name):
    return f'{schema}.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/{name}/'

raw = get(schema, 'custom-list')
names = [] if raw.startswith('@as') else ast.literal_eval(raw)
slot = next((n for n in names if get(slot_key(n), 'command').strip("'") == command), None)
if slot is None:
    slot = next(f'custom{i}' for i in range(1000) if f'custom{i}' not in names)
put(slot_key(slot), 'name', 'Superwhisper dictation (tap to start/stop)')
put(slot_key(slot), 'command', command)
put(slot_key(slot), 'binding', "['F9']")
if slot not in names:
    put(schema, 'custom-list', str(names + [slot]))
print(f'F9 runs superwhisper-x11-toggle (Cinnamon custom shortcut {slot}).')
EOF
echo "Done. Open a text editor, tap F9, talk, tap F9 again."

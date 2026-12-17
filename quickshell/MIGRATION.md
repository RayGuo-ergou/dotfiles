# Migrating from Waybar and SwayNC to this Quickshell setup

This configuration replaces Waybar modules and SwayNC with one Quickshell process. It is designed for Hyprland and uses native services instead of polling shell scripts.

## What changes

- **Bar and widgets:** Quickshell with Catppuccin Macchiato styling.
- **Workspaces:** native `Quickshell.Hyprland` objects and events.
- **Audio:** native PipeWire properties for the default sink and source.
- **Media:** native MPRIS players and controls.
- **Tray:** native StatusNotifier/SystemTray items.
- **Notifications:** Quickshell's own Freedesktop notification server, with toasts and a history flyout.
- **Clock/calendar:** native `SystemClock` and QML month/year views.

You do **not** need Waybar, SwayNC, Mako, `swaync-client`, `makoctl`, `wpctl`, `playerctl`, or the old polling scripts. `qt6ct` is not required either; Quickshell's icon theme is configured directly.

This is not a one-to-one port of every Waybar module. The active-window title was intentionally removed. Battery, network, systemd, and other Waybar-specific modules are not currently included.

## 1. Dependencies

Required:

- Hyprland with Quickshell support
- Quickshell (tested with 0.3.x)
- PipeWire
- A FiraCode Nerd Font installation
- Adwaita icons (`adwaita-icon-theme`)

Optional:

- `pavucontrol` for the volume settings cog
- MPRIS-capable applications for media controls
- Applications with StatusNotifier tray icons for the tray module

On Arch Linux, the explicitly used packages can be installed with:

```bash
sudo pacman -S --needed quickshell adwaita-icon-theme pavucontrol
```

Install **FiraCode Nerd Font** separately if it is not already present.

## 2. Install the configuration

Back up any existing `~/.config/quickshell` directory before linking this one. The repository's `links.prop` maps:

```text
$DOTFILES/quickshell=$HOME/.config/quickshell
```

For a manual installation with the repository at `~/git/dotfiles`:

```bash
ln -s "$HOME/git/dotfiles/quickshell" "$HOME/.config/quickshell"
```

The main files are:

- `shell.qml`: entry point and one bar per screen.
- `Bar.qml`: bar layout and enlarged top-left workspace wheel zone.
- `config/Theme.qml`: palette, fonts, dimensions, and shared control sizes.
- `components/`: visual widgets and popup windows.
- `services/NotificationState.qml`: notification server state, history, actions, and DND.

## 3. Disable Waybar and other notification daemons

Only one process can own `org.freedesktop.Notifications`. Do not run SwayNC or Mako alongside Quickshell's notification server.

Remove or comment out Waybar, SwayNC, and Mako autostart entries in your compositor configuration. If SwayNC is managed by systemd, disable it:

```bash
systemctl --user disable --now swaync.service
```

To stop currently running old processes:

```bash
pkill -x waybar || true
pkill -x swaync || true
pkill -x mako || true
```

Do not add Mako back to autostart. D-Bus activation can also start a notification daemon when an application sends its first notification, so start Quickshell before other applications when possible.

## 4. Start Quickshell

For a manual test run:

```bash
QS_ICON_THEME=Adwaita quickshell
```

This repository already sets the environment in `hypr/conf/env.lua`:

```lua
hl.env("QS_ICON_THEME", "Adwaita")
```

To autostart Quickshell, add this command inside the existing `hyprland.start` handler in `hypr/conf/autostart.lua`:

```lua
hl.exec_cmd("quickshell")
```

Add it to the existing handler rather than creating a second startup handler for the same command.

Quickshell watches the QML files and reloads the configuration when they change. Use `qs kill` before manually launching another copy if an instance is already running.

## 5. Waybar feature mapping

| Waybar feature | Replacement and behavior |
|---|---|
| `hyprland/workspaces` | Native workspaces per monitor, active/urgent styling, click to activate, wheel to switch relative workspaces. The transparent top-left wheel zone reaches the physical corner. |
| `hyprland/window` | Not included; the centered application title was removed. |
| `clock` | Centered date/time. Left-click toggles full date and seconds. Right-click opens the calendar with month navigation, day selection, today highlighting, and a current-year overview. |
| `pulseaudio` | Native PipeWire sink/source values. Scroll to adjust volume and click to mute/unmute. The cog opens `pavucontrol` without keeping it as a Quickshell child process. |
| `custom/music` / MPRIS | Native MPRIS track text and previous/play-pause/next controls. Disabled controls do not fall through to another action. |
| `tray` | Native SystemTray icons with left/middle/right-click and wheel handling. |
| `custom/notification` | Native Quickshell notification server, toasts, grouped history, DND, actions, and Clear history. |

### Workspace numbering caveat

This configuration uses native `workspace.name`, `workspace.id`, and `HyprlandWorkspace.activate()`. It does not preserve the old `hypr-local-workspaces goto ... --no-compact` behavior or monitor-local numbering. If you depend on that tool or monitor-prefixed workspace names, port that behavior deliberately before migrating.

Workspace scrolling currently uses the Lua dispatcher used by this repository:

```qml
Hyprland.dispatch(direction > 0
    ? 'hl.dsp.focus({ workspace = "e-1" })'
    : 'hl.dsp.focus({ workspace = "e+1" })')
```

For a different Hyprland configuration, adjust `components/Workspaces.qml` rather than assuming that dispatcher syntax is universal.

## 6. SwayNC notification migration

Stop SwayNC first, then start Quickshell as shown above. Quickshell registers `org.freedesktop.Notifications` itself; no second daemon or separate notification service command is needed.

### Behavior

- Non-transient notifications enter history immediately, even while DND is enabled.
- Toasts are shown only when DND is off. DND also hides critical toasts.
- History is grouped by application and can be collapsed per group.
- Clicking a card invokes its default action when one exists. Alternate actions appear as buttons.
- Swiping a toast right hides the toast but leaves it in history.
- Swiping a history card right or clicking its X removes it from history.
- Group X and **Clear history** dismiss the corresponding notifications.
- Opening the panel hides active toasts. Outside clicks and Escape are handled by the popup/focus-grab implementation.

### History and action lifetime

History holds at most **50** notifications in memory. SwayNC/Mako history is not imported. `keepOnReload` preserves supported notifications across QML reloads, but history is not durable storage for a full application restart.

Notification actions require the sender to remain alive and listening. A non-resident notification is dismissed after its action is invoked. If an application uses `notify-send --wait`, a finite `--expire-time` also limits how long its action handler remains available. For example, this repository's screenshot script uses a finite timeout, so actions from very old screenshot notifications eventually stop working even though their history cards remain visible.

### Timeout values used by toasts

- Positive `expireTimeout` values are interpreted as **milliseconds** by the current Quickshell implementation.
- `0` means no automatic expiry.
- `-1` selects the configuration's 6-second fallback.

## 7. Appearance customization

Edit `config/Theme.qml` for:

- `fontFamily`, `fontSize`, and `fontSizeSmall`
- Bar/module heights and shared control sizes
- Catppuccin colors and opacity
- Animation duration

The full-width bar background is disabled. Module pills and popups have their own backgrounds, so changing `Theme.module` affects module contrast without changing popup styling.

## 8. Validation and troubleshooting

### Check the configuration log

```bash
qs log -t 100 -n --any-display
```

### Test notification ownership and delivery

```bash
busctl --user status org.freedesktop.Notifications
notify-send "Quickshell" "Native notifications are active"
```

If no notifications arrive, check whether SwayNC or Mako still owns the notification name, then stop that daemon and restart Quickshell.

### Icons

If icons are missing, verify the font and Adwaita package, then launch with:

```bash
QS_ICON_THEME=Adwaita quickshell
```

Electron applications such as Slack and 1Password may log repeated `StatusNotifierItem:IconName` / `Get` warnings. These are upstream tray-property compatibility warnings, separate from icon rendering. They are harmless if tray icons and menus work. See Quickshell issue #862 for the upstream behavior.

### Qt version mismatch or Wayland crashes

If Quickshell reports that it was built against a different Qt version than the installed runtime, rebuild Quickshell before debugging the QML further. A version mismatch can produce misleading rendering and protocol errors.

## 9. Roll back

Keep the old Waybar/SwayNC files until the new setup has been validated. To roll back:

1. Stop Quickshell with `qs kill`.
2. Restore your old `~/.config/quickshell` backup if necessary.
3. Re-enable Waybar autostart.
4. Re-enable **one** notification daemon, for example:

   ```bash
   systemctl --user enable --now swaync.service
   ```

Do not run SwayNC or Mako while using Quickshell's notification server, and do not run Quickshell's notification server while using one of those daemons.

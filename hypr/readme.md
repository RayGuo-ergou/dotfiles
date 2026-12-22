```bash
systemctl --user enable --now waybar.service
systemctl --user enable --now hypridle.service
systemctl --user enable --now hyprpolkitagent.service
systemctl --user enable --now swaync.service
systemctl --user enable --now hyprpaper.service

sudo usermod -aG input $USER # For ydotool

cd $HOME/.icons # or `/usr/share/icons`
curl -LOsS https://github.com/catppuccin/cursors/releases/download/v2.0.0/catppuccin-macchiato-dark-cursors.zip
unzip catppuccin-macchiato-dark-cursors.zip
# For firefox use theme for thunar
gsettings set org.gnome.desktop.interface gtk-theme "Adwaita-dark"
```

### Curosr

Download from: https://ko-fi.com/s/a73b000d00 (not share file to follow `*Please do not distribute the files in any way.`)

Optionally add this into the install script:

```bash
*Hyprland* | *hyprland*)
  if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface cursor-theme "$THEME_NAME" || true
    gsettings set org.gnome.desktop.interface cursor-size "$SIZE" || true
  fi
  if command -v hyprctl >/dev/null 2>&1 && hyprctl setcursor "$THEME_NAME" "$SIZE"; then APPLIED=1; fi
  echo "To keep this after a restart, set XCURSOR_THEME=$THEME_NAME and XCURSOR_SIZE=$SIZE in your Hyprland config."
  ;;

```

Or just reboot is fine

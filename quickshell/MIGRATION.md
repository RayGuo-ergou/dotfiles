```bash
systemctl --user disable --now swaync.service
systemctl --user disable --now waybar.service

sudo pacman -Rns waybar swaync
```

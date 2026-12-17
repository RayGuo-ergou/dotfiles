-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

local vars = require("conf.vars")

hl.env("XCURSOR_SIZE", tostring(vars.cursorSize))
hl.env("XCURSOR_THEME", vars.cursorTheme) -- Maybe not take effect at all, but keep this here
hl.env("HYPRCURSOR_THEME", vars.cursorTheme)
hl.env("HYPRCURSOR_SIZE", tostring(vars.cursorSize))
-- hl.env("GTK_THEME", "Adwaita:dark")
hl.env("DATAGRIP_JDK", "/opt/datagrip/jbr")

-- Quickshell
hl.env("QS_ICON_THEME", "Adwaita")

-- Input method (fcitx5 / Rime)
hl.env("XMODIFIERS", "@im=fcitx") -- XWayland apps
hl.env("QT_IM_MODULE", "fcitx") -- Qt apps (e.g. Calibre)
hl.env("SDL_IM_MODULE", "fcitx") -- SDL apps / games

hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

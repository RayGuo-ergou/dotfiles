pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string fontFamily: "FiraCode Nerd Font"
    readonly property int fontSize: 16
    readonly property int fontSizeSmall: 14

    readonly property int barHeight: 48
    // Side gaps (left/right of the bar), in px.
    readonly property int barMargin: 8
    // Gaps above and below the bar, as a percentage of the screen height, so they
    // scale with the monitor (0.75% = 8px at 1080p, 11px at 1440p). The bottom gap
    // is reserved space between the bar and windows (Hyprland's top gaps_out is 0
    // so the two don't add up). Equal values keep the bar evenly spaced.
    readonly property real barTopGapPercent: 0.75
    readonly property real barBottomGapPercent: 0.75
    readonly property int moduleHeight: 36
    readonly property int moduleRadius: 12
    readonly property int controlSize: 28
    readonly property int controlRadius: 8
    readonly property int trayIconSize: 20
    readonly property int animationDuration: 120

    readonly property int mediaTextWidth: 220

    // Popups (calendar, notification centre)
    readonly property int popupGap: 10
    readonly property int popupEdgeMargin: 12
    readonly property int popupPadding: 16
    readonly property int popupRadius: 16
    readonly property int popupSpacing: 12
    readonly property int popupTitleSize: 20
    readonly property int buttonHeight: 32
    readonly property int buttonRadius: 9

    function percentOfHeight(screen, percent) {
        return Math.round((screen?.height ?? 1080) * percent / 100);
    }

    function barTopGap(screen) {
        return percentOfHeight(screen, barTopGapPercent);
    }

    function barBottomGap(screen) {
        return percentOfHeight(screen, barBottomGapPercent);
    }

    // Top edge for popups (calendar, notifications) just under the bar on this screen.
    function popupTop(screen) {
        return barTopGap(screen) + barHeight + popupGap;
    }

    // Catppuccin Macchiato
    readonly property color mauve: "#c6a0f6"
    readonly property color red: "#ed8796"
    readonly property color peach: "#f5a97f"
    readonly property color green: "#a6da95"
    readonly property color yellow: "#eed49f"
    readonly property color teal: "#8bd5ca"
    readonly property color blue: "#8aadf4"
    readonly property color lavender: "#b7bdf8"
    readonly property color text: "#cad3f5"
    readonly property color subtext1: "#b8c0e0"
    readonly property color overlay1: "#8087a2"
    readonly property color surface2: "#5b6078"
    readonly property color surface1: "#494d64"
    readonly property color surface0: "#363a4f"
    readonly property color base: "#24273a"
    readonly property color crust: "#181926"

    readonly property color bar: "#ed181926"
    readonly property color module: "#f224273a"
    readonly property color moduleBorder: "#30494d64"
}

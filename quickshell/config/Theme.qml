pragma Singleton
import QtQuick

QtObject {
    readonly property string fontFamily: "FiraCode Nerd Font"
    readonly property int fontSize: 16
    readonly property int fontSizeSmall: 14

    readonly property int barHeight: 48
    readonly property int barMargin: 8
    readonly property int barRadius: 16
    readonly property int moduleHeight: 36
    readonly property int moduleRadius: 12
    readonly property int controlSize: 28
    readonly property int controlRadius: 8
    readonly property int trayIconSize: 20
    readonly property int animationDuration: 120

    readonly property int mediaTextWidth: 220

    // Catppuccin Macchiato
    readonly property color mauve: "#c6a0f6"
    readonly property color red: "#ed8796"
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
    readonly property color barBorder: "#40494d64"
    readonly property color module: "#b3363a4f"
    readonly property color moduleBorder: "#30494d64"
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "../config"

PanelWindow {
    id: root

    required property var barWindow
    property var currentTime: new Date()
    property var selectedDate: new Date()
    property int displayedYear: currentTime.getFullYear()
    property int displayedMonth: currentTime.getMonth()
    property bool yearView: false
    readonly property var cells: monthCells(displayedYear, displayedMonth, false)

    signal closeRequested

    screen: barWindow !== null ? barWindow.screen : null
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: true
    color: "transparent"
    surfaceFormat.opaque: false
    implicitWidth: yearView ? Math.min(1400, (screen !== null ? screen.width : 1400) - 24) : 380
    implicitHeight: calendarContent.implicitHeight + 32

    anchors {
        top: true
    }

    margins {
        top: Theme.barHeight + Theme.barMargin + 10
    }

    onVisibleChanged: {
        grab.active = visible;
        if (visible) {
            yearView = false;
            goToday();
        }
    }

    onYearViewChanged: {
        if (yearView) {
            displayedYear = currentTime.getFullYear();
            displayedMonth = currentTime.getMonth();
        }
    }

    function sameDay(a, b) {
        return a !== null && b !== null && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    function monthCells(year, month, sixWeeks) {
        const offset = (new Date(year, month, 1).getDay() + 6) % 7;
        const days = new Date(year, month + 1, 0).getDate();
        const weeks = sixWeeks ? 6 : Math.ceil((offset + days) / 7);
        const result = [];
        for (let i = 0; i < weeks * 7; i++) {
            const day = i - offset + 1;
            const valid = day >= 1 && day <= days;
            result.push({
                day: valid ? day : 0,
                date: valid ? new Date(year, month, day) : null
            });
        }
        return result;
    }

    function previousMonth() {
        if (displayedMonth === 0) {
            displayedMonth = 11;
            displayedYear--;
        } else {
            displayedMonth--;
        }
    }

    function nextMonth() {
        if (displayedMonth === 11) {
            displayedMonth = 0;
            displayedYear++;
        } else {
            displayedMonth++;
        }
    }

    function goToday() {
        displayedYear = currentTime.getFullYear();
        displayedMonth = currentTime.getMonth();
        selectedDate = currentTime;
    }

    function openDay(date, month) {
        selectedDate = date;
        displayedYear = currentTime.getFullYear();
        displayedMonth = month;
        yearView = false;
    }

    component CalendarButton: Rectangle {
        id: button

        required property string text
        property int textSize: Theme.fontSizeSmall
        signal clicked

        implicitWidth: label.implicitWidth + 16
        implicitHeight: 32
        color: mouse.containsMouse ? Theme.surface1 : Theme.surface0
        radius: 9
        border.width: 1
        border.color: Theme.moduleBorder

        BarText {
            id: label

            anchors.centerIn: parent
            text: button.text
            color: Theme.text
            font.pixelSize: button.textSize
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    HyprlandFocusGrab {
        id: grab

        windows: [root, root.barWindow]
        onCleared: root.closeRequested()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: root.closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bar
        radius: 16
        border.width: 1
        border.color: Theme.surface1
        clip: true

        ColumnLayout {
            id: calendarContent

            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                BarText {
                    text: "Calendar"
                    color: Theme.text
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }

                Item {
                    Layout.fillWidth: true
                }

                CalendarButton {
                    text: root.yearView ? "Month" : "Year"
                    onClicked: root.yearView = !root.yearView
                }

                CalendarButton {
                    Layout.preferredWidth: 32
                    text: "×"
                    textSize: 22
                    onClicked: root.closeRequested()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                CalendarButton {
                    visible: !root.yearView
                    Layout.preferredWidth: 34
                    text: "‹"
                    textSize: 20
                    onClicked: root.previousMonth()
                }

                BarText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.yearView ? root.currentTime.getFullYear().toString() : Qt.formatDateTime(new Date(root.displayedYear, root.displayedMonth, 1), "MMMM yyyy")
                    color: Theme.lavender
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }

                CalendarButton {
                    text: "Today"
                    onClicked: root.goToday()
                }

                CalendarButton {
                    visible: !root.yearView
                    Layout.preferredWidth: 34
                    text: "›"
                    textSize: 20
                    onClicked: root.nextMonth()
                }
            }

            GridLayout {
                visible: !root.yearView
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 4
                columnSpacing: 4

                Repeater {
                    model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

                    delegate: BarText {
                        required property string modelData
                        required property int index

                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: index > 4 ? Theme.red : Theme.overlay1
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold
                    }
                }
            }

            GridLayout {
                visible: !root.yearView
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 6
                columnSpacing: 4

                Repeater {
                    model: root.cells

                    delegate: Rectangle {
                        id: dayCell

                        required property var modelData
                        required property int index
                        readonly property bool valid: modelData.day > 0
                        readonly property bool today: valid && root.sameDay(modelData.date, root.currentTime)
                        readonly property bool selected: valid && root.sameDay(modelData.date, root.selectedDate)

                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        opacity: valid ? 1 : 0
                        color: selected ? Theme.blue : dayMouse.containsMouse ? Theme.surface1 : today ? Theme.surface0 : "transparent"
                        radius: 9
                        border.width: today && !selected ? 1 : 0
                        border.color: Theme.blue

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.animationDuration
                            }
                        }

                        BarText {
                            anchors.centerIn: parent
                            text: dayCell.valid ? dayCell.modelData.day : ""
                            color: dayCell.selected ? Theme.crust : dayCell.today ? Theme.blue : dayCell.index % 7 > 4 ? Theme.red : Theme.text
                            font.pixelSize: Theme.fontSizeSmall
                            font.weight: dayCell.today || dayCell.selected ? Font.Bold : Font.Medium
                        }

                        MouseArea {
                            id: dayMouse

                            anchors.fill: parent
                            enabled: dayCell.valid
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedDate = dayCell.modelData.date
                        }
                    }
                }
            }

            GridLayout {
                visible: root.yearView
                Layout.fillWidth: true
                columns: 6
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: root.yearView ? 12 : 0

                    delegate: Rectangle {
                        id: monthTile

                        required property int index
                        readonly property int month: index

                        Layout.fillWidth: true
                        Layout.preferredHeight: 180
                        color: Theme.base
                        radius: 10
                        border.width: 1
                        border.color: Theme.moduleBorder

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 4

                            BarText {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: Qt.formatDateTime(new Date(root.currentTime.getFullYear(), monthTile.month, 1), "MMM")
                                color: Theme.lavender
                                font.pixelSize: 18
                                font.weight: Font.Bold

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.displayedYear = root.currentTime.getFullYear();
                                        root.displayedMonth = monthTile.month;
                                        root.yearView = false;
                                    }
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                rowSpacing: 0
                                columnSpacing: 0

                                Repeater {
                                    model: root.monthCells(root.currentTime.getFullYear(), monthTile.month, true)

                                    delegate: Rectangle {
                                        id: miniDay

                                        required property var modelData
                                        required property int index
                                        readonly property bool valid: modelData.day > 0
                                        readonly property bool today: valid && root.sameDay(modelData.date, root.currentTime)
                                        readonly property bool selected: valid && root.sameDay(modelData.date, root.selectedDate)

                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 20
                                        opacity: valid ? 1 : 0
                                        color: selected ? Theme.lavender : today ? Theme.blue : "transparent"
                                        radius: 4

                                        BarText {
                                            anchors.centerIn: parent
                                            text: miniDay.valid ? miniDay.modelData.day : ""
                                            color: miniDay.selected || miniDay.today ? Theme.crust : miniDay.index % 7 > 4 ? Theme.red : Theme.subtext1
                                            font.pixelSize: 14
                                            font.weight: miniDay.today || miniDay.selected ? Font.Bold : Font.Medium
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            enabled: miniDay.valid
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.openDay(miniDay.modelData.date, monthTile.month)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.moduleBorder
            }

            BarText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDateTime(root.selectedDate, "dddd, MMMM d, yyyy")
                color: Theme.subtext1
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
            }
        }
    }
}

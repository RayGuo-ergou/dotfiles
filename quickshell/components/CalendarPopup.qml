pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config

BarPopup {
    id: root

    // 0 = Sunday, 1 = Monday, ... 6 = Saturday
    property int weekStart: 1
    property bool showWeekNumbers: true

    readonly property var today: dateOnly(clock.date)
    property var selectedDate: dateOnly(new Date())
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    property bool yearView: false
    // Month/year dropdown under the title.
    property bool monthMenuOpen: false
    property int menuYear: viewYear
    property real menuX: 0
    property real menuY: 0

    readonly property var cells: buildCells(viewYear, viewMonth)
    readonly property bool viewingToday: !yearView && viewYear === today.getFullYear() && viewMonth === today.getMonth() && sameDay(selectedDate, today)

    // Month view sizing
    readonly property int cellWidth: 50
    readonly property int cellHeight: 42
    readonly property int cellSpacing: 4
    readonly property int weekColumnWidth: 30

    // Year view sizing: 4 months per row, 3 on narrow screens
    readonly property int yearColumns: screen !== null && screen.width < 1200 ? 3 : 4
    readonly property int miniCellWidth: 32
    readonly property int miniCellHeight: 22

    property real slideFrom: 0
    property real slideOffset: 0
    property real slideOpacity: 1

    title: Qt.formatDate(today, "dddd, d MMMM")
    // Sized from the grid only, so the varying-width footer text (selected date,
    // relative label) never resizes the popup and makes it jump around.
    implicitWidth: (yearView ? yearGrid.implicitWidth : monthView.implicitWidth) + Theme.popupPadding * 2
    keyTargets: [calendarBody]

    onVisibleChanged: {
        if (visible) {
            monthMenuOpen = false;
            yearView = false;
            goToday();
        }
    }

    SystemClock {
        id: clock

        // The calendar only cares about the date; avoid per-second rebinds.
        precision: SystemClock.Hours
    }

    // ---- date helpers ----

    function dateOnly(d) {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate());
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    function daysBetween(a, b) {
        return Math.round((dateOnly(b) - dateOnly(a)) / 86400000);
    }

    function isWeekend(d) {
        return d.getDay() === 0 || d.getDay() === 6;
    }

    // ISO-8601 week number.
    function isoWeek(d) {
        const t = dateOnly(d);
        t.setDate(t.getDate() - (t.getDay() + 6) % 7 + 3); // Thursday of this week
        const firstThursday = new Date(t.getFullYear(), 0, 4);
        firstThursday.setDate(firstThursday.getDate() - (firstThursday.getDay() + 6) % 7 + 3);
        return 1 + Math.round(daysBetween(firstThursday, t) / 7);
    }

    // Always 6 weeks so the grid height never jumps between months.
    function buildCells(year, month) {
        const first = new Date(year, month, 1);
        const offset = (first.getDay() - weekStart + 7) % 7;
        const result = [];
        for (let i = 0; i < 42; i++) {
            const date = new Date(year, month, 1 - offset + i);
            result.push({
                date: date,
                inMonth: date.getMonth() === month
            });
        }
        return result;
    }

    // Weekday for header column `index`, honouring weekStart. 2024-01-07 was a Sunday.
    function weekdayAt(index) {
        return new Date(2024, 0, 7 + (weekStart + index) % 7);
    }

    function relativeLabel(date) {
        const diff = daysBetween(today, date);
        if (diff === 0)
            return "Today";
        if (diff === 1)
            return "Tomorrow";
        if (diff === -1)
            return "Yesterday";
        return diff > 0 ? `In ${diff} days` : `${-diff} days ago`;
    }

    // ---- navigation ----

    function setView(year, month) {
        const normalized = new Date(year, month, 1);
        const target = normalized.getFullYear() * 12 + normalized.getMonth();
        const current = viewYear * 12 + viewMonth;
        if (target === current)
            return;

        const yearChanged = normalized.getFullYear() !== viewYear;
        viewYear = normalized.getFullYear();
        viewMonth = normalized.getMonth();

        // In year view only a year change moves anything.
        if (yearView && !yearChanged)
            return;
        slideAnimation.stop();
        slideFrom = target > current ? 28 : -28;
        slideAnimation.start();
    }

    // Previous/next page: a month in month view, a year in year view.
    function page(delta) {
        if (yearView)
            setView(viewYear + delta, viewMonth);
        else
            setView(viewYear, viewMonth + delta);
    }

    function select(date) {
        selectedDate = dateOnly(date);
        setView(date.getFullYear(), date.getMonth());
    }

    function moveSelection(days) {
        select(new Date(selectedDate.getFullYear(), selectedDate.getMonth(), selectedDate.getDate() + days));
    }

    function goToday() {
        select(today);
    }

    function openMonth(year, month) {
        monthMenuOpen = false;
        yearView = false;
        setView(year, month);
    }

    function toggleMonthMenu() {
        if (!monthMenuOpen) {
            menuYear = viewYear;
            // Drop down centred under the title.
            const below = titleButton.mapToItem(root.contentItem, 0, titleButton.height);
            menuX = Math.round(below.x + (titleButton.width - monthMenu.width) / 2);
            menuY = Math.round(below.y + 6);
        }
        monthMenuOpen = !monthMenuOpen;
    }

    function handleKey(event) {
        const shift = event.modifiers & Qt.ShiftModifier;

        // While the month menu is open, Escape closes just the menu (not the calendar).
        if (monthMenuOpen && event.key === Qt.Key_Escape) {
            monthMenuOpen = false;
            event.accepted = true;
            return;
        }

        switch (event.key) {
        case Qt.Key_H:
            if (shift || yearView)
                page(-1);
            else
                moveSelection(-1);
            break;
        case Qt.Key_L:
            if (shift || yearView)
                page(1);
            else
                moveSelection(1);
            break;
        case Qt.Key_Left:
            if (yearView)
                page(-1);
            else
                moveSelection(-1);
            break;
        case Qt.Key_Right:
            if (yearView)
                page(1);
            else
                moveSelection(1);
            break;
        case Qt.Key_Up:
        case Qt.Key_K:
            moveSelection(-7);
            break;
        case Qt.Key_Down:
        case Qt.Key_J:
            moveSelection(7);
            break;
        case Qt.Key_PageUp:
            page(-1);
            break;
        case Qt.Key_PageDown:
            page(1);
            break;
        case Qt.Key_T:
        case Qt.Key_Home:
            goToday();
            break;
        case Qt.Key_Y:
        case Qt.Key_M:
            yearView = !yearView;
            break;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            if (yearView)
                openMonth(selectedDate.getFullYear(), selectedDate.getMonth());
            break;
        default:
            return;
        }
        event.accepted = true;
    }

    ParallelAnimation {
        id: slideAnimation

        NumberAnimation {
            target: root
            property: "slideOffset"
            from: root.slideFrom
            to: 0
            duration: 200
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "slideOpacity"
            from: 0.25
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    component NavButton: TextButton {
        padding: 0
        implicitWidth: Theme.buttonHeight + 4
        textSize: 22
    }

    // One small month in the year view.
    component MiniMonth: Rectangle {
        id: mini

        required property int month
        readonly property var monthCells: root.buildCells(root.viewYear, month)
        readonly property bool isCurrentMonth: root.viewYear === root.today.getFullYear() && month === root.today.getMonth()

        implicitWidth: miniLayout.implicitWidth + 16
        implicitHeight: miniLayout.implicitHeight + 16
        radius: Theme.moduleRadius
        color: Theme.base
        border.width: 1
        border.color: isCurrentMonth ? Theme.blue : Theme.moduleBorder

        ColumnLayout {
            id: miniLayout

            anchors.centerIn: parent
            spacing: 4

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 26
                radius: Theme.buttonRadius
                color: miniTitleMouse.containsMouse ? Theme.surface0 : "transparent"

                BarText {
                    anchors.centerIn: parent
                    text: Qt.formatDate(new Date(2000, mini.month, 1), "MMMM")
                    color: mini.isCurrentMonth ? Theme.blue : Theme.lavender
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: miniTitleMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.openMonth(root.viewYear, mini.month)
                }
            }

            GridLayout {
                columns: 7
                rowSpacing: 1
                columnSpacing: 2

                Repeater {
                    model: 7

                    delegate: BarText {
                        required property int index
                        readonly property var day: root.weekdayAt(index)

                        Layout.preferredWidth: root.miniCellWidth
                        Layout.preferredHeight: 18
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: Qt.formatDate(day, "ddd").slice(0, 2)
                        color: root.isWeekend(day) ? Theme.red : Theme.overlay1
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                Repeater {
                    model: mini.monthCells

                    delegate: Rectangle {
                        id: miniDay

                        required property var modelData
                        readonly property bool isToday: modelData.inMonth && root.sameDay(modelData.date, root.today)
                        readonly property bool isSelected: modelData.inMonth && root.sameDay(modelData.date, root.selectedDate)

                        Layout.preferredWidth: root.miniCellWidth
                        Layout.preferredHeight: root.miniCellHeight
                        radius: 6
                        color: isToday ? Theme.blue : miniDayMouse.containsMouse && modelData.inMonth ? Theme.surface1 : "transparent"
                        border.width: isSelected && !isToday ? 1 : 0
                        border.color: Theme.lavender

                        BarText {
                            anchors.centerIn: parent
                            visible: miniDay.modelData.inMonth
                            text: miniDay.modelData.date.getDate()
                            color: miniDay.isToday ? Theme.crust : root.isWeekend(miniDay.modelData.date) ? Theme.red : Theme.subtext1
                            font.pixelSize: 13
                            font.weight: miniDay.isToday || miniDay.isSelected ? Font.Bold : Font.Medium
                        }

                        MouseArea {
                            id: miniDayMouse

                            anchors.fill: parent
                            enabled: miniDay.modelData.inMonth
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedDate = root.dateOnly(miniDay.modelData.date)
                            onDoubleClicked: {
                                root.select(miniDay.modelData.date);
                                root.yearView = false;
                            }
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: calendarBody

        Layout.fillWidth: true
        spacing: 12
        Keys.onPressed: event => root.handleKey(event)

        // ---- navigation row ----
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            NavButton {
                text: "‹"
                onClicked: {
                    root.monthMenuOpen = false;
                    root.page(-1);
                }
            }

            Rectangle {
                id: titleButton

                Layout.fillWidth: true
                implicitHeight: Theme.buttonHeight + 4
                radius: Theme.buttonRadius
                color: titleMouse.containsMouse ? Theme.surface0 : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animationDuration
                    }
                }

                BarText {
                    anchors.centerIn: parent
                    text: (root.yearView ? `${root.viewYear}` : Qt.formatDate(new Date(root.viewYear, root.viewMonth, 1), "MMMM yyyy")) + (root.monthMenuOpen ? "  ▴" : "  ▾")
                    color: Theme.lavender
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: titleMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleMonthMenu()
                }

                // ---- month / year dropdown ----
                // Both live on the window's content item, outside all layouts, so they
                // stack (and take clicks) above everything else in the popup.

                // Click anywhere outside the menu to close it.
                MouseArea {
                    parent: root.contentItem
                    anchors.fill: parent
                    z: 100
                    visible: root.monthMenuOpen
                    onClicked: root.monthMenuOpen = false
                    onWheel: function (wheel) {
                        wheel.accepted = true;
                    }
                }

                Rectangle {
                    id: monthMenu

                    parent: root.contentItem
                    z: 101
                    visible: root.monthMenuOpen
                    x: root.menuX
                    y: root.menuY
                    width: 300
                    height: menuLayout.implicitHeight + 20
                    radius: Theme.moduleRadius
                    color: Theme.base
                    border.width: 1
                    border.color: Theme.surface1

                    // Swallow clicks/wheel on the menu background so they don't reach the grid.
                    MouseArea {
                        anchors.fill: parent
                        onWheel: function (wheel) {
                            const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                            if (delta !== 0)
                                root.menuYear += delta > 0 ? -1 : 1;
                        }
                    }

                    ColumnLayout {
                        id: menuLayout

                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        // year stepper
                        RowLayout {
                            Layout.fillWidth: true

                            NavButton {
                                text: "‹"
                                onClicked: root.menuYear--
                            }

                            BarText {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: root.menuYear
                                color: root.menuYear === root.today.getFullYear() ? Theme.blue : Theme.text
                                font.pixelSize: 16
                                font.weight: Font.Bold
                            }

                            NavButton {
                                text: "›"
                                onClicked: root.menuYear++
                            }
                        }

                        // months
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            rowSpacing: 4
                            columnSpacing: 4

                            Repeater {
                                model: 12

                                delegate: Rectangle {
                                    id: monthOption

                                    required property int index
                                    readonly property bool isViewed: !root.yearView && root.menuYear === root.viewYear && index === root.viewMonth
                                    readonly property bool isCurrent: root.menuYear === root.today.getFullYear() && index === root.today.getMonth()

                                    Layout.fillWidth: true
                                    implicitHeight: 34
                                    radius: Theme.buttonRadius
                                    color: isViewed ? Theme.blue : optionMouse.containsMouse ? Theme.surface1 : "transparent"
                                    border.width: isCurrent && !isViewed ? 1 : 0
                                    border.color: Theme.lavender

                                    BarText {
                                        anchors.centerIn: parent
                                        text: Qt.formatDate(new Date(2000, monthOption.index, 1), "MMM")
                                        color: monthOption.isViewed ? Theme.crust : Theme.text
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.weight: monthOption.isViewed || monthOption.isCurrent ? Font.Bold : Font.Medium
                                    }

                                    MouseArea {
                                        id: optionMouse

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.openMonth(root.menuYear, monthOption.index)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            TextButton {
                text: root.yearView ? "Month" : "Year"
                padding: 20
                implicitHeight: Theme.buttonHeight + 4
                onClicked: {
                    root.monthMenuOpen = false;
                    root.yearView = !root.yearView;
                }
            }

            TextButton {
                text: "Today"
                padding: 20
                implicitHeight: Theme.buttonHeight + 4
                enabled: !root.viewingToday
                opacity: enabled ? 1 : 0.4
                onClicked: {
                    root.monthMenuOpen = false;
                    root.yearView = false;
                    root.goToday();
                }
            }

            NavButton {
                text: "›"
                onClicked: {
                    root.monthMenuOpen = false;
                    root.page(1);
                }
            }
        }

        // ---- month view / year view ----
        Item {
            Layout.fillWidth: true
            implicitWidth: root.yearView ? yearGrid.implicitWidth : monthView.implicitWidth
            implicitHeight: root.yearView ? yearGrid.implicitHeight : monthView.implicitHeight
            clip: true

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton

                onWheel: function (wheel) {
                    const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                    if (delta === 0)
                        return;
                    root.page(delta > 0 ? -1 : 1);
                    wheel.accepted = true;
                }
            }

            RowLayout {
                id: monthView

                anchors.horizontalCenter: parent.horizontalCenter
                spacing: root.cellSpacing
                visible: !root.yearView

                // ISO week numbers
                ColumnLayout {
                    visible: root.showWeekNumbers
                    Layout.alignment: Qt.AlignTop
                    spacing: root.cellSpacing

                    BarText {
                        Layout.preferredWidth: root.weekColumnWidth
                        Layout.preferredHeight: 24
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Wk"
                        color: Theme.surface2
                        font.pixelSize: 12
                    }

                    Repeater {
                        model: 6

                        delegate: BarText {
                            required property int index

                            Layout.preferredWidth: root.weekColumnWidth
                            Layout.preferredHeight: root.cellHeight
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            // Week of the Monday in this row.
                            text: root.isoWeek(root.cells[index * 7 + (8 - root.weekStart) % 7].date)
                            color: Theme.overlay1
                            font.pixelSize: 12
                        }
                    }
                }

                ColumnLayout {
                    spacing: root.cellSpacing
                    opacity: root.slideOpacity
                    transform: Translate {
                        x: root.slideOffset
                    }

                    // weekday header
                    RowLayout {
                        spacing: root.cellSpacing

                        Repeater {
                            model: 7

                            delegate: BarText {
                                required property int index
                                readonly property var day: root.weekdayAt(index)

                                Layout.preferredWidth: root.cellWidth
                                Layout.preferredHeight: 24
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: Qt.formatDate(day, "ddd")
                                color: root.isWeekend(day) ? Theme.red : Theme.overlay1
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                        }
                    }

                    GridLayout {
                        columns: 7
                        rowSpacing: root.cellSpacing
                        columnSpacing: root.cellSpacing

                        Repeater {
                            model: root.cells

                            delegate: Rectangle {
                                id: cell

                                required property var modelData
                                readonly property bool isToday: root.sameDay(modelData.date, root.today)
                                readonly property bool isSelected: root.sameDay(modelData.date, root.selectedDate)

                                Layout.preferredWidth: root.cellWidth
                                Layout.preferredHeight: root.cellHeight
                                radius: Theme.buttonRadius
                                color: isToday ? Theme.blue : cellMouse.containsMouse ? Theme.surface1 : isSelected ? Theme.surface0 : "transparent"
                                border.width: isSelected && !isToday ? 1 : 0
                                border.color: Theme.lavender

                                Behavior on color {
                                    ColorAnimation {
                                        duration: Theme.animationDuration
                                    }
                                }

                                BarText {
                                    anchors.centerIn: parent
                                    text: cell.modelData.date.getDate()
                                    opacity: cell.modelData.inMonth ? 1 : 0.35
                                    color: cell.isToday ? Theme.crust : root.isWeekend(cell.modelData.date) ? Theme.red : Theme.text
                                    font.pixelSize: Theme.fontSize
                                    font.weight: cell.isToday || cell.isSelected ? Font.Bold : Font.Medium
                                }

                                MouseArea {
                                    id: cellMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.select(cell.modelData.date)
                                }
                            }
                        }
                    }
                }
            }

            GridLayout {
                id: yearGrid

                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.yearView
                columns: root.yearColumns
                rowSpacing: 12
                columnSpacing: 12
                opacity: root.slideOpacity
                transform: Translate {
                    x: root.slideOffset
                }

                Repeater {
                    // Only build the 12 mini months while the year view is open.
                    model: root.yearView ? 12 : 0

                    delegate: MiniMonth {
                        required property int index

                        month: index
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.moduleBorder
        }

        // ---- selected date summary ----
        // Plain anchored texts with fixed shares of the width (no layout and no implicit
        // width), so a different date never moves anything or resizes the popup.
        Item {
            Layout.fillWidth: true
            implicitHeight: relativeText.implicitHeight

            BarText {
                id: relativeText

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.4
                elide: Text.ElideRight
                text: root.relativeLabel(root.selectedDate)
                color: Theme.lavender
                font.weight: Font.Bold
            }

            BarText {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * 0.6
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideLeft
                text: Qt.formatDate(root.selectedDate, "ddd d MMM yyyy") + `  ·  Wk ${root.isoWeek(root.selectedDate)}`
                color: Theme.subtext1
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
}

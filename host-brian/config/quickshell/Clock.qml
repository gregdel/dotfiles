import QtQuick
import Quickshell

BarSection {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    StatText {
        text: Qt.formatDateTime(clock.date, "ddd dd MMM")
        color: Appearance.textDim
    }

    StatText {
        text: Qt.formatDateTime(clock.date, "hh:mm")
        color: Appearance.textBright
        font.bold: true
    }

    // Previous, current and next month side by side, like `cal -3`, with
    // Monday-first weeks. The arrows page by a month; reopening returns to
    // the current one.
    popup: BarPopup {
        id: calendar

        readonly property date today: clock.date
        property int year: today.getFullYear()
        property int month: today.getMonth()

        function shift(delta) {
            var d = new Date(year, month + delta, 1)
            year = d.getFullYear()
            month = d.getMonth()
        }

        cardWidth: 660
        spacing: 8

        onOpenedChanged: {
            if (opened) {
                year = today.getFullYear()
                month = today.getMonth()
            }
        }

        component NavButton: Rectangle {
            id: nav

            property string icon
            signal activated

            width: 24
            height: 24
            radius: 12
            color: navMouse.containsMouse ? Appearance.hoverBackground : "transparent"

            Behavior on color { ColorAnimation { duration: Appearance.hoverDuration } }

            Text {
                anchors.centerIn: parent
                text: nav.icon
                color: Appearance.textDim
                font.family: Appearance.fontFamily
                font.pixelSize: 16
            }

            MouseArea {
                id: navMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: nav.activated()
            }
        }

        // One month: name, Monday-first weekday initials and six weeks,
        // leaving the neighbouring months' cells blank.
        component Month: Column {
            id: monthView

            property int year
            property int month
            readonly property bool current: year === calendar.year && month === calendar.month
            // Cells before the 1st: getDay() is 0 for Sunday, so Monday -> 0.
            readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7
            readonly property real cell: width / 7

            spacing: 4

            Text {
                width: parent.width
                height: 24
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: Qt.formatDate(new Date(monthView.year, monthView.month, 1), "MMMM yyyy")
                color: monthView.current ? Appearance.textColor : Appearance.textDim
                font.family: Appearance.fontFamily
                font.pixelSize: 14
                font.bold: monthView.current
                font.capitalization: Font.Capitalize
            }

            Grid {
                width: parent.width
                columns: 7

                Repeater {
                    model: 7

                    Text {
                        required property int index

                        width: monthView.cell
                        height: 24
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        // Locale day numbers: 0 = Sunday.
                        text: Qt.locale().dayName((index + 1) % 7, Locale.NarrowFormat)
                        color: index >= 5 ? Appearance.inactiveColor : Appearance.textFaint
                        font.family: Appearance.fontFamily
                        font.pixelSize: 11
                    }
                }

                Repeater {
                    model: 42

                    Item {
                        required property int index

                        readonly property date day: new Date(monthView.year, monthView.month,
                            index - monthView.offset + 1)
                        readonly property bool inMonth: day.getMonth() === monthView.month
                        readonly property bool isToday: inMonth
                            && day.toDateString() === calendar.today.toDateString()

                        width: monthView.cell
                        height: 30

                        Rectangle {
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            radius: 13
                            color: parent.isToday ? Appearance.accentColor : "transparent"
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: parent.inMonth
                            text: parent.day.getDate()
                            color: parent.isToday ? Appearance.barBackground
                                : index % 7 >= 5 ? Appearance.textDim
                                : Appearance.textColor
                            font.family: Appearance.fontFamily
                            font.pixelSize: 13
                            font.bold: parent.isToday
                        }
                    }
                }
            }
        }

        // Arrows sit at the ends of the month-name row.
        Item {
            width: parent.width
            height: months.implicitHeight

            Row {
                id: months

                readonly property real monthWidth: (width - spacing * 2) / 3

                width: parent.width
                spacing: 20

                Repeater {
                    model: [-1, 0, 1]

                    Month {
                        required property int modelData
                        readonly property date first: new Date(calendar.year, calendar.month + modelData, 1)

                        width: months.monthWidth
                        year: first.getFullYear()
                        month: first.getMonth()
                    }
                }
            }

            NavButton {
                anchors.left: parent.left
                icon: String.fromCodePoint(0xF0141)
                onActivated: calendar.shift(-1)
            }

            NavButton {
                anchors.right: parent.right
                icon: String.fromCodePoint(0xF0142)
                onActivated: calendar.shift(1)
            }
        }
    }
}

// Session lock, run by quickshell-lock.service. Locks on start and exits
// once unlocked. If it dies while locked, sway keeps the screen locked; the
// service restarts it, and the new instance takes over the lock.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

ShellRoot {
    id: root

    property string buffer: ""
    property bool failed: false
    property bool checking: pam.active

    readonly property string wallpaper: Quickshell.env("HOME") + "/pictures/wallpaper.jpg"
    readonly property color accent: "#c4a000"
    readonly property color danger: "#cc6666"
    readonly property color fg: "#e0e0e0"

    function submit() {
        if (pam.active || buffer.length === 0)
            return
        failed = false
        pam.start()
    }

    PamContext {
        id: pam
        configDirectory: "pam"
        config: "password.conf"

        onResponseRequiredChanged: {
            if (responseRequired) {
                respond(root.buffer)
                root.buffer = ""
            }
        }

        onCompleted: result => {
            // The only path that unlocks.
            if (result === PamResult.Success) {
                lock.locked = false
                quitTimer.start()
            } else {
                root.buffer = ""
                root.failed = true
            }
        }
    }

    // Let the unlock request reach the compositor before exiting.
    Timer {
        id: quitTimer
        interval: 300
        onTriggered: Qt.quit()
    }

    // Tells the service's ExecStartPost that the screen is covered.
    Process {
        id: markSecure
        command: ["touch", Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-lock.secure"]
    }

    WlSessionLock {
        id: lock
        locked: true

        onSecureChanged: if (secure) markSecure.running = true

        WlSessionLockSurface {
            id: surface
            color: "#101010"

            Image {
                id: wallpaper
                anchors.fill: parent
                source: "file://" + root.wallpaper
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: false
            }

            MultiEffect {
                anchors.fill: parent
                source: wallpaper
                visible: wallpaper.status === Image.Ready
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                brightness: -0.35
            }

            SystemClock {
                id: clock
                precision: SystemClock.Seconds
            }

            Item {
                anchors.fill: parent
                focus: true

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        root.submit()
                    } else if (event.key === Qt.Key_Backspace) {
                        root.buffer = root.buffer.slice(0, -1)
                    } else if (event.key === Qt.Key_Escape) {
                        root.buffer = ""
                    } else if (event.text.length > 0 && event.text.charCodeAt(0) >= 0x20) {
                        root.buffer += event.text
                        root.failed = false
                    }
                    event.accepted = true
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "hh:mm")
                        color: root.fg
                        font.family: "monospace"
                        font.pixelSize: 120
                        font.weight: Font.Light
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Qt.formatDateTime(clock.date, "dddd d MMMM")
                        color: root.fg
                        opacity: 0.7
                        font.family: "monospace"
                        font.pixelSize: 22
                    }

                    Item { width: 1; height: 40 }

                    Rectangle {
                        id: field
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 320
                        height: 48
                        radius: height / 2
                        color: "#b0101010"
                        border.width: 2
                        border.color: root.failed ? root.danger
                            : root.checking ? root.accent
                            : root.buffer.length > 0 ? root.accent : "#40ffffff"

                        Behavior on border.color { ColorAnimation { duration: 150 } }

                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            visible: root.buffer.length > 0

                            Repeater {
                                model: Math.min(root.buffer.length, 24)

                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: root.fg
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: root.buffer.length === 0
                            text: root.checking ? "checking…"
                                : root.failed ? "wrong password"
                                : "type to unlock"
                            color: root.failed ? root.danger : root.fg
                            opacity: root.failed ? 1 : 0.5
                            font.family: "monospace"
                            font.pixelSize: 15
                        }

                        SequentialAnimation {
                            id: shake
                            NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -12; duration: 50 }
                            NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 12; duration: 50 }
                            NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -6; duration: 50 }
                            NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
                        }

                        Connections {
                            target: root
                            function onFailedChanged() { if (root.failed) shake.start() }
                        }
                    }
                }
            }
        }
    }
}

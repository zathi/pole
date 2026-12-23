import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.pills as Pills
import qs.services
import qs.settings

// The bottom of this screen as it would be: the real minimap and dock, which feel
// nothing here, and the corner drawn, since the real one follows what is saved.
Item {
    id: root

    property bool hangs: false
    property bool up: true
    property bool named: false // user and host
    property var view: ({}) // the choices it follows
    property bool points: false // as if the pointer were on an app
    readonly property bool there: up && !(view.pillsOff ?? []).includes(output)
    function has(part: string): bool {
        return !(view.cornerOff ?? []).includes(part);
    }

    readonly property string output: QsWindow.window?.screen?.name ?? ""

    enabled: false

    Pills.Minimap {
        ink: Ink.shell
        output: root.output
        screenWidth: Screen.width
        screenHeight: Screen.height
        hanging: root.hangs
        up: root.there && root.view.minimap && Niri.available
    }
    Pills.Dock {
        ink: Ink.shell
        output: root.output
        hanging: root.hangs
        up: root.there
        icon: Pills.Spec.icons[root.view.dockIcons]
        grows: root.view.dockGrows
        shows: root.view.dockShows
        pointed: root.points ? keys[Math.floor(keys.length / 2)] ?? "" : ""
    }
    Pills.Base {
        ink: Ink.shell
        id: corner

        side: Qt.AlignRight
        hanging: root.hangs
        up: root.there && row.width > 0
        implicitWidth: row.width + 2 * Pills.Spec.paddockPadding
        width: Math.ceil(implicitWidth) // whole pixels, or a line shows between it and its ear
        implicitHeight: Pills.Spec.paddockHeight
        Behavior on implicitWidth { enabled: corner.rise > 0; Morph {} }

        FileView {
            id: host
            path: root.named ? "/proc/sys/kernel/hostname" : ""
            blockLoading: true
            printErrors: false
        }
        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
        // while the pill grows, what is new waits inside it
        Item {
            anchors.fill: parent
            clip: true

            Row {
                id: row
                anchors.right: parent.right
                anchors.rightMargin: Pills.Spec.paddockPadding
                height: parent.height
                spacing: Pills.Spec.paddockGap

                Label {
                    grow: 1
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeLabelPointer
                    font.letterSpacing: 0
                    color: Ink.shell.textTertiary
                    text: `${Quickshell.env("USER")}@${host.text().trim()}`
                    visible: root.named
                }
                Label {
                    grow: 1
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeLabelPointer
                    font.letterSpacing: 0
                    color: Ink.shell.textTertiary
                    text: Tray.items.length || 3
                    visible: root.has("apps")
                }
                Repeater {
                    model: [["bell", "notifications"], ["network", "web"], ["volume", "volume"]].filter(p => root.has(p[0]))

                    Icon {
                        required property var modelData
                        anchors.verticalCenter: parent.verticalCenter
                        size: Pills.Spec.paddockIcon
                        name: modelData[1]
                        color: Ink.shell.textSecondary
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.has("clock") || root.has("date")

                    Label {
                        grow: 1
                        color: Ink.shell.textPrimary
                        text: Dates.hour(clock.date, root.view.clock === "12")
                        visible: root.has("clock")
                    }
                    Label {
                        grow: 1
                        type: Livery.typeCaptionPointer
                        color: Ink.shell.textSecondary
                        text: `${clock.date.getDate()} ${Dates.months[clock.date.getMonth()].slice(0, 3)}`
                        visible: root.has("date")
                    }
                }
            }
        }
    }
}

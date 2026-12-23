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

    readonly property string output: QsWindow.window?.screen?.name ?? ""

    enabled: false

    Pills.Minimap {
        output: root.output
        screenWidth: Screen.width
        screenHeight: Screen.height
        hanging: root.hangs
        up: root.up && Niri.available
    }
    Pills.Dock {
        output: root.output
        hanging: root.hangs
        up: root.up
    }
    Pills.Base {
        id: corner

        side: Qt.AlignRight
        hanging: root.hangs
        up: root.up
        implicitWidth: row.width + 2 * Pills.Spec.paddockPadding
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
        Row {
            id: row
            anchors.right: parent.right
            anchors.rightMargin: Pills.Spec.paddockPadding
            height: parent.height
            spacing: Pills.Spec.paddockGap

            Label {
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Dark.textTertiary
                text: `${Quickshell.env("USER")}@${host.text().trim()}`
                visible: root.named
            }
            Repeater {
                model: ["notifications", "web", "volume"]

                Icon {
                    required property string modelData
                    anchors.verticalCenter: parent.verticalCenter
                    size: Pills.Spec.paddockIcon
                    name: modelData
                    color: Dark.textSecondary
                }
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                color: Dark.textPrimary
                text: Qt.formatTime(clock.date, "HH:mm")
            }
        }
    }
}

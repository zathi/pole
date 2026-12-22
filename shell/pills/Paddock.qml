import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.pills

// Status, only when it has something to say, then the background apps. With
// neither there is nothing to show, and it leaves.
Base {
    id: root

    property string output

    readonly property bool sharing: Sharing.on
    property bool offline: false
    readonly property bool speaks: sharing || offline || Power.available
    readonly property bool named: Options.identity && !speaks
    readonly property bool filled: speaks || named || Tray.items.length > 0

    side: Qt.AlignRight
    implicitWidth: row.width + 2 * Spec.paddockPadding
    implicitHeight: Spec.paddockHeight

    Behavior on implicitWidth {
        enabled: root.rise > 0
        Morph {}
    }

    // the network takes a moment to answer, at start and between two networks
    Timer {
        interval: Spec.offlineAfter
        running: Network.available && !Network.online
        onRunningChanged: if (!running && Network.online) root.offline = false
        onTriggered: root.offline = true
    }
    Connections {
        target: Network
        function onAvailableChanged(): void {
            if (!Network.available)
                root.offline = false;
        }
        function onOnlineChanged(): void {
            if (Network.online)
                root.offline = false;
        }
    }
    FileView {
        id: host
        path: Options.identity ? "/proc/sys/kernel/hostname" : ""
        blockLoading: true
        printErrors: false
    }

    Row {
        id: row
        anchors.right: parent.right
        anchors.rightMargin: Spec.paddockPadding
        height: parent.height
        spacing: Spec.paddockGap

        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: Dark.signalCritical
            visible: root.sharing
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel
            visible: root.offline

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Dark.signalCaution
            }
            Mono {
                color: Dark.textBody
                text: "offline"
            }
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel
            visible: Power.available

            Sectors {
                anchors.verticalCenter: parent.verticalCenter
                width: Kit.Spec.loadingWidth
                height: Kit.Spec.loadingHeight
                gap: Kit.Spec.loadingGap
                value: Power.percent / 100
                lit: Dark.textPrimary
                unlit: Dark.lineDefault
            }
            Mono {
                color: Dark.textBody
                text: Power.percent
            }
        }
        Mono {
            anchors.verticalCenter: parent.verticalCenter
            text: Quickshell.env("USER") + "@" + host.text().trim()
            visible: root.named
        }
        Rectangle {
            id: rule
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.hairline
            height: Spec.paddockLine
            color: Dark.lineHairline
            visible: (root.speaks || root.named) && Tray.items.length > 0
        }
        Repeater {
            model: ScriptModel { values: Pins.pinned }

            TrayApp {
                required property var modelData
                anchors.verticalCenter: parent?.verticalCenter
                item: modelData
                output: root.output
            }
        }
        // all of them, on the pill or not. It opens the panel
        Mono {
            id: count
            anchors.verticalCenter: parent.verticalCenter
            color: more.containsMouse ? Dark.textPrimary : Dark.textTertiary
            text: Tray.items.length
            visible: Tray.items.length > 0
        }
    }

    // the status says how the computer is; a click opens where it is changed
    MouseArea {
        parent: root.touch
        x: 0
        width: Tray.items.length > 0 ? row.x + rule.x : parent.width
        height: parent.height
        enabled: root.speaks || root.named
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Modality.keys = false;
            Shared.toggle("quick settings");
            Shared.output = root.output;
        }
    }

    // from the last app to the end of the screen
    MouseArea {
        id: more
        parent: root.touch
        x: row.x + count.x - Spec.paddockGap / 2
        width: parent.width - x
        height: parent.height
        enabled: count.visible
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Modality.keys = false;
            Shared.toggle("background apps");
            Shared.output = root.output;
        }
    }

    component Mono: Label {
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: Dark.textTertiary
    }
}

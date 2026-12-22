import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.pills

// The background apps, then the notifications, the computer and the clock. Each part opens its panel.
Base {
    id: root

    property string output

    readonly property var weekdays: ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]
    readonly property bool sharing: Sharing.on
    property bool offline: false
    readonly property bool speaks: sharing || offline || Power.available
    readonly property bool named: Options.identity && !speaks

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

    SystemClock {
        id: now
        precision: SystemClock.Minutes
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
        Mono {
            anchors.verticalCenter: parent.verticalCenter
            text: Quickshell.env("USER") + "@" + host.text().trim()
            visible: root.named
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
        // the number of apps, on the pill or not
        Spot {
            id: apps
            opens: "background apps"
            quiet: Dark.textTertiary
            visible: Tray.items.length > 0
            Accessible.name: `background apps, ${Tray.items.length}`

            Mono {
                anchors.verticalCenter: parent.verticalCenter
                color: apps.ink
                text: Tray.items.length
            }
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.hairline
            height: Spec.paddockLine
            color: Dark.lineHairline
            visible: apps.visible
        }

        Spot {
            id: bell
            readonly property var waiting: Notifications.list
            opens: "notifications"
            Accessible.name: waiting.length > 0 ? `notifications, ${waiting.length}` : "notifications"

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: "notifications"
                color: bell.ink

                Point {
                    anchors.right: parent.right
                    implicitWidth: Spec.bellPoint
                    implicitHeight: Spec.bellPoint
                    flag: bell.waiting.some(n => n.urgency === NotificationUrgency.Critical) ? Dark.signalCritical : Dark.signalAsk
                    visible: bell.waiting.length > 0
                }
            }
        }
        // the wheel over it is the volume
        Spot {
            id: status
            opens: "quick settings"
            Accessible.name: "quick settings"
            onScrolled: up => Audio.step(up, false)

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: Network.hasWifi && !Network.wired ? "wifi" : "web"
                color: Network.connected ? status.ink : Dark.textDisabled
                visible: !root.offline
            }
            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Dark.signalCaution
                visible: root.offline
            }
            Mono {
                anchors.verticalCenter: parent.verticalCenter
                color: Dark.textBody
                text: "offline"
                visible: root.offline
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: "volume"
                color: Audio.muted ? Dark.textTertiary : status.ink
                visible: Audio.available
            }
            Blocks {
                value: Audio.volume / 100
                visible: Audio.available && !Audio.muted
            }
            Mono {
                anchors.verticalCenter: parent.verticalCenter
                text: "muted"
                visible: Audio.available && Audio.muted
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: "battery"
                color: status.ink
                visible: Power.available
            }
            Blocks {
                value: Power.percent / 100
                visible: Power.available
            }
            Mono {
                anchors.verticalCenter: parent.verticalCenter
                color: Dark.textBody
                text: Power.percent
                visible: Power.available
            }
        }
        Spot {
            id: clock
            opens: "calendar"
            corner: true
            Accessible.name: `${time.text}, ${date.text}`

            Column {
                anchors.verticalCenter: parent.verticalCenter

                Label {
                    id: time
                    font.weight: Kit.Spec.partWeight
                    color: Dark.textPrimary
                    text: `${Dates.two(now.date.getHours())}:${Dates.two(now.date.getMinutes())}`
                }
                Label {
                    id: date
                    type: Livery.typeCaptionPointer
                    color: clock.ink
                    text: `${root.weekdays[now.date.getDay()]} ${now.date.getDate()} ${Dates.months[now.date.getMonth()].slice(0, 3)}`
                }
            }
        }
    }

    // A part that opens a panel. It is felt from the top of the pill to the edge of
    // the screen, and the last one to the corner.
    component Spot: Row {
        id: spot

        property string opens
        property bool corner: false
        property color quiet: Dark.textSecondary
        readonly property bool on: Shared.open === opens && Shared.output === root.output
        readonly property color ink: on || felt.containsMouse ? Dark.textPrimary : quiet

        signal scrolled(bool up)

        height: parent.height
        spacing: Livery.spaceIconLabel
        Accessible.role: Accessible.Button

        MouseArea {
            id: felt

            property real turned: 0 // a touchpad sends many small ones

            parent: root.touch
            x: row.x + spot.x - Spec.paddockGap / 2
            width: spot.corner ? parent.width - x : spot.width + Spec.paddockGap
            height: parent.height
            visible: spot.visible
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Modality.keys = false;
                Shared.toggle(spot.opens);
                Shared.output = root.output;
            }
            onWheel: event => {
                turned += event.angleDelta.y;
                if (Math.abs(turned) < Spec.mapNotch)
                    return;
                spot.scrolled(turned > 0);
                turned = 0;
            }
        }
    }
    component Blocks: Sectors {
        anchors.verticalCenter: parent?.verticalCenter
        width: Kit.Spec.loadingWidth
        height: Kit.Spec.loadingHeight
        gap: Kit.Spec.loadingGap
        lit: Dark.textPrimary
        unlit: Dark.lineDefault
    }
    component Mono: Label {
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: Dark.textTertiary
    }
}

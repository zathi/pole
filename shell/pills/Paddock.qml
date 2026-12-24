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
    property real room: Infinity // up to the dock

    readonly property var weekdays: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    readonly property bool sharing: Sharing.on
    property bool offline: false
    readonly property bool speaks: sharing || offline && has("network") || Power.available
    readonly property bool named: Options.identity && !speaks
    function has(part: string): bool {
        return !Options.cornerOff.includes(part);
    }
    used: has("bell") || status.there || has("clock") || has("date") || named || sharing || has("apps") && Tray.items.length > 0

    // the date hides first where it would come too near the dock. What is in the row is
    // summed without the clock, or its width would ask for itself
    readonly property bool dated: {
        const others = row.children.filter(c => c !== clock && c.visible && c.width > 0);
        const whole = others.reduce((sum, c) => sum + c.width + Spec.paddockGap, 0)
            + (has("clock") ? time.implicitWidth + Spec.paddockDate : 0) + date.implicitWidth;
        return has("date") && whole + Spec.paddockPadding + Spec.paddockEnd <= room;
    }

    cut: true
    lit: Options.lit
    side: Qt.AlignRight
    implicitWidth: row.width + Spec.paddockPadding + Spec.paddockEnd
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
        anchors.rightMargin: Spec.paddockEnd
        height: parent.height
        spacing: Spec.paddockGap

        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: Livery.signalCritical
            visible: root.sharing
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            color: Livery.textTertiary
            text: Quickshell.env("USER") + "@" + host.text().trim()
            visible: root.named
        }
        Repeater {
            model: ScriptModel { values: root.has("apps") ? Pins.pinned : [] }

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
            visible: Tray.items.length > 0 && root.has("apps")
            Accessible.name: `Background apps, ${Tray.items.length}`

            IconWell {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.well
                width: Math.max(size, number.implicitWidth + 2 * Spec.wellPadding)
                radius: Livery.radiusControlS

                Label {
                    id: number
                    anchors.centerIn: parent
                    font.weight: Kit.Spec.partWeight
                    text: Tray.items.length
                }
            }
        }
        Line { visible: (apps.visible || root.sharing || root.named) && (bell.visible || status.visible || clock.visible) }

        Spot {
            id: bell
            readonly property var waiting: Notifications.list
            opens: "notifications"
            visible: root.has("bell")
            Accessible.name: waiting.length > 0 ? `Notifications, ${waiting.length}` : "Notifications"

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: "notifications"
                color: bell.ink

                Point {
                    anchors.right: parent.right
                    implicitWidth: Spec.bellPoint
                    implicitHeight: Spec.bellPoint
                    flag: bell.waiting.some(n => n.urgency === NotificationUrgency.Critical) ? Livery.signalCritical : Livery.signalAsk
                    visible: bell.waiting.length > 0
                }
            }
        }
        // the wheel over it is the volume
        Spot {
            id: status
            opens: "quick settings"
            readonly property bool net: root.has("network")
            readonly property bool sound: root.has("volume") && Audio.available
            readonly property bool there: net || sound || Power.available
            visible: there
            Accessible.name: "Quick settings"
            onScrolled: up => Audio.step(up, false)

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: Network.hasWifi && !Network.wired ? "wifi" : "web"
                color: Network.connected ? status.ink : Livery.textDisabled
                visible: status.net && !root.offline
            }
            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Livery.signalCaution
                visible: status.net && root.offline
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                color: Livery.textBody
                text: "Offline"
                visible: status.net && root.offline
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Spec.paddockIcon
                name: Audio.icon
                color: Audio.muted ? Livery.textTertiary : status.ink
                visible: status.sound
            }
            Blocks {
                value: Audio.volume / 100
                high: Audio.loud / 100
                visible: status.sound && !Audio.muted
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                color: Livery.textTertiary
                text: "Muted"
                visible: status.sound && Audio.muted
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
            Label {
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.pixelSize: Spec.valueText * grow
                font.letterSpacing: 0
                color: Livery.textBody
                text: Power.percent
                visible: Power.available
            }
        }
        Line { visible: (bell.visible || status.visible) && clock.visible }
        Spot {
            id: clock
            opens: "calendar"
            corner: true
            visible: root.has("clock") || root.dated
            spacing: Spec.paddockDate
            Accessible.name: `${time.text}, ${date.text}`

            Label {
                id: time
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeSectionPointer
                lineHeightMode: Text.ProportionalHeight // a fixed one hides where the baseline is
                lineHeight: 1
                font.features: ({ tnum: 1 })
                text: Dates.time(now.date)
                visible: root.has("clock")
            }
            Label {
                id: date
                y: time.visible ? time.y + time.baselineOffset - baselineOffset : (parent.height - height) / 2
                lineHeightMode: Text.ProportionalHeight
                lineHeight: 1
                color: clock.ink
                text: `${root.weekdays[now.date.getDay()]} ${now.date.getDate()} ${Dates.months[now.date.getMonth()].slice(0, 3)}`
                visible: root.dated
            }
        }
    }

    // A part that opens a panel. It is felt from the top of the pill to the edge of
    // the screen, and the last one to the corner.
    component Spot: Row {
        id: spot

        property string opens
        property bool corner: false
        property color quiet: Livery.textSecondary
        readonly property bool on: Shared.open === opens && Shared.output === root.output
        readonly property color ink: on || felt.containsMouse ? Livery.textPrimary : quiet

        signal scrolled(bool up)

        height: parent.height
        spacing: Spec.paddockGap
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
        lit: Livery.textPrimary
        unlit: Livery.lineDefault
    }
    component Line: Item {
        anchors.verticalCenter: parent?.verticalCenter
        width: Spec.hairline + 2 * (Spec.paddockLineGap - Spec.paddockGap) // the row adds its gap
        height: Spec.paddockLine

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Spec.hairline
            height: parent.height
            color: Livery.lineDefault
        }
    }
}

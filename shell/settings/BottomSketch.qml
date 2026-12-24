import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.kit as Kit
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
    // the whole of the screen is wider than the banner: this much shows all three, side by side
    readonly property real needs: dock.full + 2 * (corner.full + corner.beside + Pills.Spec.paddockClear)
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
        id: dock
        ink: Ink.shell
        output: root.output
        hanging: root.hangs
        up: root.there
        icon: Pills.Spec.icons[root.view.dockIcons]
        grows: root.view.dockGrows
        shows: root.view.dockShows
        lit: root.view.shelfLit
        pointed: root.points ? keys[Math.floor(keys.length / 2)] ?? "" : ""
    }
    // as pills/Paddock.qml: the apps, then the notifications and the computer, then the clock
    Pills.Base {
        id: corner

        readonly property bool named: root.named && !Power.available // the battery takes its place
        readonly property bool apps: root.has("apps")
        readonly property bool bell: root.has("bell")
        readonly property bool net: root.has("network")
        readonly property bool sound: root.has("volume")
        readonly property bool state: bell || net || sound || Power.available
        readonly property bool timed: root.has("clock")
        readonly property bool clocked: timed || root.has("date")
        readonly property real full: row.width + Pills.Spec.paddockPadding + Pills.Spec.paddockEnd
        readonly property real page: Screen.width * Pills.Spec.design / Math.max(1, Math.min(Screen.width, Screen.height))
        // the date hides first where it would come too near the dock
        readonly property bool dated: {
            const others = row.children.filter(c => c !== when && c.visible && c.width > 0);
            const whole = others.reduce((sum, c) => sum + c.width + Pills.Spec.paddockGap, 0)
                + (timed ? time.implicitWidth + Pills.Spec.paddockDate : 0) + date.implicitWidth;
            return root.has("date") && whole + Pills.Spec.paddockPadding + Pills.Spec.paddockEnd
                <= (page - dock.full) / 2 - Pills.Spec.paddockClear - beside;
        }

        ink: Ink.shell
        lit: root.view.shelfLit
        side: Qt.AlignRight
        hanging: root.hangs
        up: root.there && row.width > 0
        implicitWidth: full
        cut: true
        implicitHeight: Pills.Spec.paddockHeight
        Behavior on implicitWidth { enabled: corner.rise > 0; Morph {} }

        FileView {
            id: host
            path: root.named ? "/proc/sys/kernel/hostname" : ""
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
            anchors.rightMargin: Pills.Spec.paddockEnd
            height: parent.height
            spacing: Pills.Spec.paddockGap

            Words {
                color: Ink.shell.textTertiary
                text: `${Quickshell.env("USER")}@${host.text().trim()}`
                visible: corner.named
            }
            IconWell {
                anchors.verticalCenter: parent.verticalCenter
                size: Pills.Spec.well
                width: Math.max(size, number.implicitWidth + 2 * Pills.Spec.wellPadding)
                radius: Livery.radiusControlS
                color: Ink.theme === "light" ? Ink.shell.bgControl : Ink.theme === "high-contrast" ? Ink.shell.bgHover : Ink.shell.lineDefault
                visible: corner.apps

                Words {
                    id: number
                    anchors.horizontalCenter: parent.horizontalCenter
                    font.weight: Kit.Spec.partWeight
                    text: Tray.items.length || 3
                }
            }
            Line { visible: (corner.apps || corner.named) && (corner.state || corner.clocked) }

            Sign { name: "notifications"; visible: corner.bell }
            Sign { name: Network.hasWifi && !Network.wired ? "wifi" : "web"; visible: corner.net }
            Sign { name: Audio.icon; visible: corner.sound }
            Blocks {
                value: Audio.volume / 100
                high: Audio.loud / 100
                visible: corner.sound && !Audio.muted
            }
            Words {
                color: Ink.shell.textTertiary
                text: "Muted"
                visible: corner.sound && Audio.muted
            }
            Sign { name: "battery"; visible: Power.available }
            Blocks { value: Power.percent / 100; visible: Power.available }
            Words {
                type: Livery.typeLabelPointer
                font.pixelSize: Pills.Spec.valueText
                font.letterSpacing: 0
                color: Ink.shell.textBody
                text: Power.percent
                visible: Power.available
            }
            Line { visible: corner.state && corner.clocked }

            Row {
                id: when
                height: parent.height
                spacing: Pills.Spec.paddockDate
                visible: corner.timed || corner.dated

                Words {
                    id: time
                    type: Livery.typeSectionPointer
                    lineHeightMode: Text.ProportionalHeight // a fixed one hides where the baseline is
                    lineHeight: 1
                    font.features: ({ tnum: 1 })
                    text: Dates.hour(now.date, root.view.clock === "12")
                    visible: corner.timed
                }
                Label {
                    id: date
                    grow: 1
                    y: time.visible ? time.y + time.baselineOffset - baselineOffset : (parent.height - height) / 2
                    lineHeightMode: Text.ProportionalHeight
                    lineHeight: 1
                    color: Ink.shell.textSecondary
                    text: `${["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][now.date.getDay()]} ${now.date.getDate()} ${Dates.months[now.date.getMonth()].slice(0, 3)}`
                    visible: corner.dated
                }
            }
        }
    }

    component Words: Label {
        anchors.verticalCenter: parent?.verticalCenter
        grow: 1
        color: Ink.shell.textPrimary
    }
    component Sign: Icon {
        anchors.verticalCenter: parent?.verticalCenter
        size: Pills.Spec.paddockIcon
        color: Ink.shell.textSecondary
    }
    component Blocks: Sectors {
        anchors.verticalCenter: parent?.verticalCenter
        width: Kit.Spec.loadingWidth
        height: Kit.Spec.loadingHeight
        gap: Kit.Spec.loadingGap
        lit: Ink.shell.textPrimary
        unlit: Ink.shell.lineDefault
        over: Ink.shell.signalCaution
    }
    component Line: Item {
        anchors.verticalCenter: parent?.verticalCenter
        width: Pills.Spec.hairline + 2 * (Pills.Spec.paddockLineGap - Pills.Spec.paddockGap) // the row adds its gap
        height: Pills.Spec.paddockLine

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Pills.Spec.hairline
            height: parent.height
            color: Ink.shell.lineDefault
        }
    }
}

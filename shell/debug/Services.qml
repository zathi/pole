import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services as Pole

// The cards, two or three across.
Item {
    id: root

    readonly property int columns: width > 1100 ? 3 : 2
    readonly property real cell: (width - 2 * Livery.spaceSection - (columns - 1) * Livery.spaceGroup) / columns

    implicitHeight: grid.height + 2 * Livery.spaceSection

    function yes(on: bool): string {
        return on ? "Yes" : "No";
    }
    function time(seconds: real): string {
        const whole = Math.floor(seconds);
        return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, "0")}`;
    }
    function dump(): string {
        return grid.children.filter(card => card.facts !== undefined).map(card =>
            [`${card.name}: ${card.available ? "available" : "not available, " + card.why}`]
                .concat(card.facts.map(fact => `  ${fact[0]}: ${fact[1]}`)).join("\n")).join("\n");
    }

    Grid {
        id: grid
        x: Livery.spaceSection
        y: Livery.spaceSection
        columns: root.columns
        columnSpacing: Livery.spaceGroup
        rowSpacing: Livery.spaceSection

        Card {
            width: root.cell
            name: "niri"
            available: Pole.Niri.available
            why: Pole.Niri.why
            facts: !available ? [] : [
                ["Workspace", Pole.Niri.focusedWorkspace ? `${Pole.Niri.focusedWorkspace.output} ${Pole.Niri.focusedWorkspace.idx}` : "None"],
                ["Workspaces", Pole.Niri.workspaces.length],
                ["Windows", Object.keys(Pole.Niri.windows).length],
                ["Focused", Pole.Niri.focusedWindow?.app_id ?? "None"],
                ["Title", Pole.Niri.focusedWindow?.title ?? ""],
                ["Scrolled to", Pole.Niri.views[Pole.Niri.focusedWorkspace?.id]?.x ?? "Unknown"],
                ["Gap", Pole.Niri.gap],
                ["Centres a single column", root.yes(Pole.Niri.centersSingle)],
                ["Overview", Pole.Niri.overview ? "Open" : "Closed"],
                ["Keyboard", Pole.Niri.layouts[Pole.Niri.layout] ?? "Unknown"],
                ["Screen streams", `${Pole.Casts.list.length} active of ${Pole.Niri.casts.length}`]
            ].concat(Pole.Casts.list.map(c => [c.app || "Unknown app", c.live ? "Live" : "Not live"]))

            Button {
                text: "Toggle overview"
                size: Livery.sizeHeightDense
                enabled: Pole.Niri.available
                onClicked: Pole.Niri.toggleOverview()
            }
        }

        Card {
            width: root.cell
            name: "Music"
            available: Pole.Players.available
            why: Pole.Players.why
            facts: !available ? [] : [
                ["Source", Pole.Players.source],
                ["Title", Pole.Players.title],
                ["Artist", Pole.Players.artist],
                ["Album", Pole.Players.album],
                ["State", Pole.Players.playing ? "Playing" : "Paused"],
                ["Position", `${root.time(Pole.Players.position)} of ${root.time(Pole.Players.length)}`],
                ["Cover", root.yes(Pole.Players.cover !== "")],
                ["Players", Pole.Players.players.length]
            ]

            Row {
                spacing: Livery.spaceIconLabel

                Button {
                    text: "Previous"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canGoPrevious ?? false
                    onClicked: Pole.Players.previous()
                }
                Button {
                    text: Pole.Players.playing ? "Pause" : "Play"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canTogglePlaying ?? false
                    onClicked: Pole.Players.toggle()
                }
                Button {
                    text: "Next"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canGoNext ?? false
                    onClicked: Pole.Players.next()
                }
            }
        }

        Card {
            width: root.cell
            name: "Notifications"
            available: Pole.Notifications.available
            why: Pole.Notifications.why
            facts: !available ? [] : [["Waiting", Pole.Notifications.list.length]].concat(
                Pole.Notifications.list.slice(-5).map(n =>
                    [`${n.appName} ${Qt.formatTime(Pole.Notifications.times[n.id], "HH:mm")}`, n.summary]))

            Row {
                spacing: Livery.spaceIconLabel

                Button {
                    text: "Take them"
                    size: Livery.sizeHeightDense
                    enabled: !Pole.Notifications.claimed && Pole.Bus.ready && Pole.Notifications.owner === 0
                    onClicked: Pole.Notifications.claim()
                }
                Button {
                    text: "Clear"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Notifications.list.length > 0
                    onClicked: Pole.Notifications.clear()
                }
            }
        }

        Card {
            width: root.cell
            name: "Sound"
            available: Pole.Audio.available
            why: Pole.Audio.why
            facts: !available ? [] : [
                ["Output", Pole.Audio.nameOf(Pole.Audio.sink)],
                ["Volume", `${Pole.Audio.volume}${Pole.Audio.muted ? ", muted" : ""}`],
                ["Outputs", Pole.Audio.sinks.length],
                ["Input", Pole.Audio.hasSource ? Pole.Audio.nameOf(Pole.Audio.source) : "None"],
                ["Input volume", `${Pole.Audio.sourceVolume}${Pole.Audio.sourceMuted ? ", muted" : ""}`],
                ["Inputs", Pole.Audio.sources.length],
                ["Listening", Pole.Audio.listeners.join(", ") || "Nobody"]
            ]

            Slider {
                width: parent.width
                step: Pole.Steps.fine
                value: Pole.Audio.volume
                enabled: Pole.Audio.available
                onMoved: to => Pole.Audio.setVolume(to)
            }
            Row {
                spacing: Livery.spaceIconLabel

                Button {
                    text: "Step down"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Audio.available
                    onClicked: Pole.Audio.step(false, false)
                }
                Button {
                    text: "Step up"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Audio.available
                    onClicked: Pole.Audio.step(true, false)
                }
                Toggle {
                    anchors.verticalCenter: parent.verticalCenter
                    on: Pole.Audio.muted
                    enabled: Pole.Audio.available
                    onToggled: on => Pole.Audio.mute(on)
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeCaptionPointer
                    text: "Mute"
                }
            }
        }

        Card {
            width: root.cell
            name: "Battery"
            available: Pole.Power.available
            why: Pole.Power.why
            facts: (!available ? [] : [
                ["Charge", Pole.Power.percent],
                ["State", Pole.Power.charging ? "Charging" : Pole.Power.unplugged ? "In use" : "Plugged in"],
                ["Minutes left", Pole.Power.minutes || "Unknown"]
            ]).concat(Pole.Power.devices.map(d => [d.model, Math.round(d.percentage * 100)]))
        }

        Card {
            width: root.cell
            name: "Power profile"
            available: Pole.Power.hasProfiles
            why: Pole.Power.profilesWhy
            facts: !available ? [] : [["In use", Pole.Power.title(Pole.Power.profile)]]

            Segmented {
                model: Pole.Power.profiles.map(Pole.Power.title)
                current: Pole.Power.profiles.indexOf(Pole.Power.profile)
                visible: Pole.Power.hasProfiles
                onChosen: i => Pole.Power.setProfile(Pole.Power.profiles[i])
            }
        }

        Card {
            width: root.cell
            name: "Network"
            available: Pole.Network.available
            why: Pole.Network.why
            facts: !available ? [] : [
                ["Connection", Pole.Network.name || "None"],
                ["Online", root.yes(Pole.Network.online)],
                ["Sign-in page", root.yes(Pole.Network.portal)],
                ["Wi-Fi", Pole.Network.hasWifi ? (Pole.Network.wifiOn ? "On" : "Off") : Pole.Network.wifiWhy]
            ].concat(Pole.Network.networks.slice(0, 5).map(n => [n.name, Math.round(n.signalStrength * 100)]))
        }

        Card {
            width: root.cell
            name: "Bluetooth"
            available: Pole.Bluetooth.available
            why: Pole.Bluetooth.why
            facts: !available ? [] : [
                ["On", root.yes(Pole.Bluetooth.on)],
                ["Blocked", root.yes(Pole.Bluetooth.blocked)]
            ].concat(Pole.Bluetooth.mine.map(d => [d.name, d.connected ? "Connected" : "Not connected"]))
        }

        Card {
            width: root.cell
            name: "Background apps"
            available: Pole.Tray.available
            why: Pole.Tray.why
            facts: !available ? [] : Pole.Tray.items.length === 0 ? [["Apps", "None"]]
                : Pole.Tray.items.map(item => [Pole.Tray.label(item), Pole.Tray.state(item)])
        }

        Card {
            width: root.cell
            name: "Brightness"
            available: Pole.Backlight.available
            why: Pole.Backlight.why
            facts: !available ? [] : [["Screen", Pole.Backlight.device], ["Brightness", Pole.Backlight.percent]]

            Slider {
                width: parent.width
                step: Pole.Steps.fine
                value: Pole.Backlight.percent
                visible: Pole.Backlight.available
                onMoved: to => Pole.Backlight.set(to)
            }
        }

        Card {
            width: root.cell
            name: "Transfers"
            available: Pole.Transfers.available
            why: Pole.Transfers.why
            facts: Pole.Transfers.list.length === 0 ? [["Running", "None"]]
                : Pole.Transfers.list.map(t => [t.name,
                    `${t.done} of ${t.total}${t.stalled ? ", stalled" : ""}`])
        }
    }
}

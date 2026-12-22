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
        return on ? "yes" : "no";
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
                ["workspace", Pole.Niri.focusedWorkspace ? `${Pole.Niri.focusedWorkspace.output} ${Pole.Niri.focusedWorkspace.idx}` : "none"],
                ["workspaces", Pole.Niri.workspaces.length],
                ["windows", Object.keys(Pole.Niri.windows).length],
                ["focused", Pole.Niri.focusedWindow?.app_id ?? "none"],
                ["title", Pole.Niri.focusedWindow?.title ?? ""],
                ["scrolled to", Pole.Niri.views[Pole.Niri.focusedWorkspace?.id]?.x ?? "unknown"],
                ["gap", Pole.Niri.gap],
                ["centres a single column", root.yes(Pole.Niri.centersSingle)],
                ["overview", Pole.Niri.overview ? "open" : "closed"],
                ["keyboard", Pole.Niri.layouts[Pole.Niri.layout] ?? "unknown"],
                ["screen streams", `${Pole.Casts.list.length} active of ${Pole.Niri.casts.length}`]
            ].concat(Pole.Casts.list.map(c => [c.app || "unknown app", c.live ? "live" : "not live"]))

            Button {
                text: "toggle overview"
                size: Livery.sizeHeightDense
                enabled: Pole.Niri.available
                onClicked: Pole.Niri.toggleOverview()
            }
        }

        Card {
            width: root.cell
            name: "music"
            available: Pole.Players.available
            why: Pole.Players.why
            facts: !available ? [] : [
                ["source", Pole.Players.source],
                ["title", Pole.Players.title],
                ["artist", Pole.Players.artist],
                ["album", Pole.Players.album],
                ["state", Pole.Players.playing ? "playing" : "paused"],
                ["position", `${root.time(Pole.Players.position)} of ${root.time(Pole.Players.length)}`],
                ["cover", root.yes(Pole.Players.cover !== "")],
                ["players", Pole.Players.players.length]
            ]

            Row {
                spacing: Livery.spaceIconLabel

                Button {
                    text: "previous"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canGoPrevious ?? false
                    onClicked: Pole.Players.previous()
                }
                Button {
                    text: Pole.Players.playing ? "pause" : "play"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canTogglePlaying ?? false
                    onClicked: Pole.Players.toggle()
                }
                Button {
                    text: "next"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Players.current?.canGoNext ?? false
                    onClicked: Pole.Players.next()
                }
            }
        }

        Card {
            width: root.cell
            name: "notifications"
            available: Pole.Notifications.available
            why: Pole.Notifications.why
            facts: !available ? [] : [["waiting", Pole.Notifications.list.length]].concat(
                Pole.Notifications.list.slice(-5).map(n =>
                    [`${n.appName} ${Qt.formatTime(Pole.Notifications.times[n.id], "HH:mm")}`, n.summary]))

            Row {
                spacing: Livery.spaceIconLabel

                Button {
                    text: "take them"
                    size: Livery.sizeHeightDense
                    enabled: !Pole.Notifications.claimed && Pole.Bus.ready && Pole.Notifications.owner === 0
                    onClicked: Pole.Notifications.claim()
                }
                Button {
                    text: "clear"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Notifications.list.length > 0
                    onClicked: Pole.Notifications.clear()
                }
            }
        }

        Card {
            width: root.cell
            name: "sound"
            available: Pole.Audio.available
            why: Pole.Audio.why
            facts: !available ? [] : [
                ["output", Pole.Audio.nameOf(Pole.Audio.sink)],
                ["volume", `${Pole.Audio.volume}${Pole.Audio.muted ? ", muted" : ""}`],
                ["outputs", Pole.Audio.sinks.length],
                ["input", Pole.Audio.hasSource ? Pole.Audio.nameOf(Pole.Audio.source) : "none"],
                ["input volume", `${Pole.Audio.sourceVolume}${Pole.Audio.sourceMuted ? ", muted" : ""}`],
                ["inputs", Pole.Audio.sources.length],
                ["listening", Pole.Audio.listeners.join(", ") || "nobody"]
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
                    text: "step down"
                    size: Livery.sizeHeightDense
                    enabled: Pole.Audio.available
                    onClicked: Pole.Audio.step(false, false)
                }
                Button {
                    text: "step up"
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
                    text: "mute"
                }
            }
        }

        Card {
            width: root.cell
            name: "battery"
            available: Pole.Power.available
            why: Pole.Power.why
            facts: (!available ? [] : [
                ["charge", Pole.Power.percent],
                ["state", Pole.Power.charging ? "charging" : Pole.Power.onBattery ? "in use" : "plugged in"],
                ["minutes left", Pole.Power.minutes || "unknown"]
            ]).concat(Pole.Power.devices.map(d => [d.model, Math.round(d.percentage * 100)]))
        }

        Card {
            width: root.cell
            name: "power profile"
            available: Pole.Power.hasProfiles
            why: Pole.Power.profilesWhy
            facts: !available ? [] : [["in use", Pole.Power.profile]]

            Segmented {
                model: Pole.Power.profiles
                current: Pole.Power.profiles.indexOf(Pole.Power.profile)
                visible: Pole.Power.hasProfiles
                onChosen: i => Pole.Power.setProfile(Pole.Power.profiles[i])
            }
        }

        Card {
            width: root.cell
            name: "network"
            available: Pole.Network.available
            why: Pole.Network.why
            facts: !available ? [] : [
                ["connection", Pole.Network.name || "none"],
                ["online", root.yes(Pole.Network.online)],
                ["sign-in page", root.yes(Pole.Network.portal)],
                ["wi-fi", Pole.Network.hasWifi ? (Pole.Network.wifiOn ? "on" : "off") : Pole.Network.wifiWhy]
            ].concat(Pole.Network.networks.slice(0, 5).map(n => [n.name, Math.round(n.signalStrength * 100)]))
        }

        Card {
            width: root.cell
            name: "bluetooth"
            available: Pole.Bluetooth.available
            why: Pole.Bluetooth.why
            facts: !available ? [] : [
                ["on", root.yes(Pole.Bluetooth.on)],
                ["blocked", root.yes(Pole.Bluetooth.blocked)]
            ].concat(Pole.Bluetooth.mine.map(d => [d.name, d.connected ? "connected" : "not connected"]))
        }

        Card {
            width: root.cell
            name: "background apps"
            available: Pole.Tray.available
            why: Pole.Tray.why
            facts: !available ? [] : Pole.Tray.items.length === 0 ? [["apps", "none"]]
                : Pole.Tray.items.map(item => [Pole.Tray.label(item), Pole.Tray.state(item)])
        }

        Card {
            width: root.cell
            name: "brightness"
            available: Pole.Backlight.available
            why: Pole.Backlight.why
            facts: !available ? [] : [["screen", Pole.Backlight.device], ["brightness", Pole.Backlight.percent]]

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
            name: "transfers"
            available: Pole.Transfers.available
            why: Pole.Transfers.why
            facts: Pole.Transfers.list.length === 0 ? [["running", "none"]]
                : Pole.Transfers.list.map(t => [t.name,
                    `${t.done} of ${t.total}${t.stalled ? ", stalled" : ""}`])
        }
    }
}

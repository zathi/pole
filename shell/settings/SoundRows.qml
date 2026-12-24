import QtQuick
import Quickshell.Services.Mpris
import qs
import qs.kit
import qs.services
import qs.settings

// Where sound goes and where it comes from. The volume is in the banner; the
// microphone's level is under the microphones.
Cards {
    Card {
        at: "left"
        label: "Plays on"

        SettingRow {
            title: Audio.why
            enabled: false
            visible: !Audio.available
        }
        Devices {
            icon: "volume"
            nodes: Audio.sinks
            used: Audio.sink
            visible: count > 0
            onChosen: node => Audio.useSink(node)
        }
        SpeakerTest {}
    }
    Card {
        at: "left"
        label: "Listens with"

        SettingRow {
            title: "No microphone"
            enabled: false
            visible: !Audio.hasSource
        }
        Devices {
            icon: "microphone"
            nodes: Audio.sources
            used: Audio.source
            visible: count > 0
            onChosen: node => Audio.useSource(node)
        }
        SettingRow {
            title: "Level"
            visible: Audio.hasSource

            Slider {
                anchors.verticalCenter: parent.verticalCenter
                width: Spec.levelWidth
                ground: look.bgGroup
                value: Audio.sourceVolume
                enabled: !Audio.sourceMuted
                onMoved: to => Audio.setSourceVolume(to)
            }
            Toggle {
                anchors.verticalCenter: parent.verticalCenter
                on: !Audio.sourceMuted
                Accessible.name: "Microphone on"
                onToggled: on => Audio.muteSource(!on)
            }
        }
    }
    Tones { at: "right" }
    AppVolumes { at: "right" }
    Parts {
        at: "right"
        name: "ignoredPlayers"
        label: "Players"
        none: "An app shows up here once it plays"
        parts: [...new Set([...Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld")).map(p => p.identity), ...Draft.base.ignoredPlayers])]
            .filter(p => p !== "").sort().map(p => [p, p, "Off, Pole does not show what it plays"])
    }
}

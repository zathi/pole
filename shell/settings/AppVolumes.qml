import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// How loud each app is, while it plays. PipeWire remembers it, not Pole.
Card {
    id: root

    readonly property list<PwNode> playing: Pipewire.nodes.values.filter(n => n.isStream && n.type === PwNodeType.AudioOutStream)

    label: "Apps"

    // a node has no volume until something tracks it
    PwObjectTracker { objects: root.playing }

    SettingRow {
        title: "An app shows up here while it plays"
        visible: root.playing.length === 0
    }
    Repeater {
        model: ScriptModel { values: [...root.playing] }
        visible: false // the card counts its visible rows

        SettingRow {
            id: row

            required property PwNode modelData
            readonly property string media: modelData.properties["media.name"] ?? ""

            title: Audio.appOf(modelData)
            text: Privacy.hides("media") || media === title ? "" : media

            Slider {
                anchors.verticalCenter: parent.verticalCenter
                width: Spec.levelWidth
                ground: look.bgGroup
                value: Audio.percent(row.modelData)
                enabled: !(row.modelData.audio?.muted ?? true)
                Accessible.name: `Volume of ${row.title}`
                onMoved: to => {
                    if (row.modelData.audio)
                        row.modelData.audio.volume = to / 100;
                }
            }
            Toggle {
                anchors.verticalCenter: parent.verticalCenter
                on: !(row.modelData.audio?.muted ?? false)
                Accessible.name: `${row.title} on`
                onToggled: on => {
                    if (row.modelData.audio)
                        row.modelData.audio.muted = !on;
                }
            }
        }
    }
}

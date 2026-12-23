import QtQuick
import Quickshell.Services.Mpris
import qs
import qs.kit
import qs.services
import qs.settings

// Where sound goes and where it comes from. The volume is in the banner; the
// microphone's level is on its own row.
Column {
    id: root

    spacing: Spec.gap

    component Side: Column {
        id: side

        property string label
        property string none
        property bool ready
        property var nodes
        property var current
        property Component level

        signal chosen(var node)

        width: root.width
        spacing: Spec.labelGap

        SmallLabel { text: side.label }
        Group {
            width: parent.width

            SettingRow {
                title: side.none
                enabled: false
                visible: !side.ready
            }
            Repeater {
                model: side.nodes
                visible: false // the group counts its visible rows

                SettingRow {
                    id: row

                    required property var modelData
                    readonly property bool used: modelData === side.current

                    title: Audio.nameOf(modelData)

                    Row {
                        spacing: Livery.spacePanel

                        Loader {
                            anchors.verticalCenter: parent.verticalCenter
                            active: row.used && side.level !== null
                            visible: active
                            sourceComponent: side.level
                        }
                        Status {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "In use"
                            visible: row.used
                        }
                        Button {
                            text: "Use"
                            visible: !row.used
                            onClicked: side.chosen(row.modelData)
                        }
                    }
                }
            }
        }
    }

    Side {
        label: "Output"
        none: Audio.why
        ready: Audio.available
        nodes: Audio.sinks
        current: Audio.sink
        onChosen: node => Audio.useSink(node)
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "Volume" }
        Group {
            width: parent.width

            Setting { name: "volumeStep" }
            Setting { name: "volumeLimit" }
            SpeakerTest {}
        }
    }
    Side {
        label: "Input"
        none: "No microphone"
        ready: Audio.hasSource
        nodes: Audio.sources
        current: Audio.source
        level: Row {
            spacing: Livery.spacePanel

            Slider {
                anchors.verticalCenter: parent.verticalCenter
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
        onChosen: node => Audio.useSource(node)
    }
    Parts {
        width: parent.width
        name: "ignoredPlayers"
        label: "Players"
        none: "An app shows up here once it plays"
        parts: [...new Set([...Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld")).map(p => p.identity), ...Draft.base.ignoredPlayers])]
            .filter(p => p !== "").sort().map(p => [p, p, "Off, Pole does not show what it plays"])
    }
}

import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// Volume and device, for what you hear and for what hears you.
Column {
    id: root

    property string query
    readonly property bool any: output.any || input.any

    spacing: Spec.gap

    component Side: Column {
        id: side

        property string label
        property string none
        property bool ready
        property int volume
        property bool muted
        property var nodes
        property var current
        readonly property var found: nodes.filter(n => root.query === "" || Pages.has(`${label} device ${Audio.nameOf(n)}`, root.query))
        readonly property bool level: root.query === "" || Pages.has(`${label} volume mute`, root.query)

        signal volumeAsked(int to)
        signal muteAsked(bool on)
        signal chosen(var node)

        width: root.width
        spacing: Spec.labelGap
        readonly property bool any: level || found.length > 0
        visible: any

        SmallLabel { text: side.label }
        Group {
            width: parent.width

            SettingRow {
                title: "volume"
                text: !side.ready ? side.none : side.muted ? "muted" : ""
                enabled: side.ready
                visible: side.level

                Row {
                    spacing: Livery.spacePanel

                    Slider {
                        anchors.verticalCenter: parent.verticalCenter
                        ground: look.bgGroup
                        value: side.volume
                        enabled: side.ready && !side.muted
                        onMoved: to => side.volumeAsked(to)
                    }
                    Toggle {
                        anchors.verticalCenter: parent.verticalCenter
                        on: side.ready && !side.muted
                        Accessible.name: `${side.label} on`
                        onToggled: on => side.muteAsked(!on)
                    }
                }
            }
            Repeater {
                model: side.found
                visible: false // the group counts its visible rows

                SettingRow {
                    required property var modelData
                    title: Audio.nameOf(modelData)
                    opens: true
                    selected: modelData === side.current
                    onClicked: side.chosen(modelData)
                }
            }
        }
    }

    Side {
        id: output
        label: "output"
        none: Audio.why
        ready: Audio.available
        volume: Audio.volume
        muted: Audio.muted
        nodes: Audio.sinks
        current: Audio.sink
        onVolumeAsked: to => Audio.setVolume(to)
        onMuteAsked: on => Audio.mute(on)
        onChosen: node => Audio.useSink(node)
    }
    Side {
        id: input
        label: "input"
        none: "no microphone"
        ready: Audio.hasSource
        volume: Audio.sourceVolume
        muted: Audio.sourceMuted
        nodes: Audio.sources
        current: Audio.source
        onVolumeAsked: to => Audio.setSourceVolume(to)
        onMuteAsked: on => Audio.muteSource(on)
        onChosen: node => Audio.useSource(node)
    }
}

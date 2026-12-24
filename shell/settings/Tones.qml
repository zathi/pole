import QtQuick
import qs
import qs.config
import qs.kit
import qs.services
import qs.settings

// What Pole itself plays. A button plays its sound as it is chosen here, saved or not:
// you asked for it, so it is heard also where the others are not.
Card {
    id: root

    readonly property bool on: Draft.base.sounds
    // by the names Chimes gives them
    readonly property var moments: [["arrive", "Notification"], ["critical", "Needs you"], ["finished", "Finished"], ["unlock", "Unlock"],
        ["device", "Device connected"], ["step", "Volume"], ["shot", "Screenshot"], ["panel", "Panel opens"]]

    function hear(moment: string): void {
        Chimes.preview(moment, Draft.base.soundStyle, Draft.base.soundVolume);
    }

    label: "Sounds"

    Setting { name: "sounds" }
    Setting {
        name: "soundStyle"
        onChose: root.hear("arrive")
    }
    SettingRow {
        readonly property string name: "soundVolume"

        title: Pages.settings[name].title
        text: Pages.mute
        enabled: root.on
        changed: Draft.changed(name)
        delta: `${Config.all[name].is} → ${Draft.base[name]}`
        selected: Pages.found === name

        Slider {
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.levelWidth
            ground: look.bgGroup
            step: 5
            value: Draft.base.soundVolume
            enabled: root.on
            Accessible.name: Pages.settings.soundVolume.title
            onMoved: to => {
                Draft.put({ soundVolume: to });
                Draft.show("soundVolume", "");
            }
        }
    }
    Repeater {
        model: root.moments
        visible: false // the card counts its visible rows

        SettingRow {
            id: row

            required property var modelData

            title: modelData[1]
            least: Spec.orderRow
            enabled: root.on

            Button {
                anchors.verticalCenter: parent.verticalCenter
                size: Livery.sizeHeightDense
                kind: "ghost"
                icon: "play"
                enabled: root.on
                Accessible.name: `Play ${row.title}`
                onClicked: root.hear(row.modelData[0])
            }
        }
    }
    Label {
        x: Livery.spacePanel
        width: parent.width - 2 * x
        topPadding: Livery.spaceControls
        bottomPadding: Livery.spaceControls
        type: Livery.typeBodyPointer
        wrapMode: Text.WordWrap
        color: root.look.textTertiary
        text: "Silent in games, while recording and in Quiet"
    }
}

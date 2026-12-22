import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The volume, and what it is the volume of.
Hero {
    shaded: false
    caption: Audio.available ? Audio.nameOf(Audio.sink) : Audio.why
    buttons: [
        Button {
            text: Audio.muted ? "unmute" : "mute"
            visible: Audio.available
            onClicked: Audio.mute(!Audio.muted)
        }
    ]

    Label {
        x: Spec.padding
        y: Spec.padding
        type: Livery.typeDisplayLPointer
        color: Audio.available && !Audio.muted ? Dark.textPrimary : Dark.textDisabled
        text: !Audio.available ? "–" : Audio.volume === 100 ? "MAX" : Audio.volume
    }
}

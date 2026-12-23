import QtQuick
import qs
import qs.kit
import qs.settings

// A small window in a theme, whatever the surface around it wears.
Surface {
    id: root

    required property var ink // livery's tokens in that theme
    property string text

    width: Spec.sampleWidth
    height: Spec.sampleHeight
    radius: Livery.radiusControlL
    color: ink["bg.ground"]
    Accessible.role: Accessible.StaticText
    Accessible.name: `a window in ${text}`

    Column {
        x: Livery.spaceControls
        y: Livery.spaceControls
        width: parent.width - 2 * x
        spacing: Livery.spaceIconLabel

        Label {
            type: Livery.typeCaptionPointer
            color: root.ink["text.primary"]
            text: root.text
        }
        Repeater {
            model: Spec.sampleLines

            Rectangle {
                required property real modelData
                width: parent.width * modelData
                height: Spec.sampleLine
                radius: height / 2
                color: root.ink["text.disabled"]
            }
        }
        Rectangle {
            width: parent.width * Spec.sampleButton
            height: Spec.sampleButtonHeight
            radius: Livery.radiusKey
            color: root.ink["button.primary.bg"]
        }
    }
}

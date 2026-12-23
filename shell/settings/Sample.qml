import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// A small window in the theme in force, whatever the surface around it wears.
Surface {
    id: root

    width: Spec.sampleWidth
    height: Spec.sampleHeight
    radius: Livery.radiusControlL
    color: Livery.bgGround
    Accessible.role: Accessible.StaticText
    Accessible.name: `a window in ${words.text}`

    Column {
        x: Livery.spaceControls
        y: Livery.spaceControls
        width: parent.width - 2 * x
        spacing: Livery.spaceIconLabel

        Label {
            id: words
            type: Livery.typeCaptionPointer
            color: Livery.textPrimary
            text: Pages.say("theme", Config.now.theme)
        }
        Repeater {
            model: Spec.sampleLines

            Rectangle {
                required property real modelData
                width: parent.width * modelData
                height: Spec.sampleLine
                radius: height / 2
                color: Livery.textDisabled
            }
        }
        Rectangle {
            width: parent.width * Spec.sampleButton
            height: Spec.sampleButtonHeight
            radius: Livery.radiusKey
            color: Livery.buttonPrimaryBg
        }
    }
}

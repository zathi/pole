import QtQuick
import qs
import qs.kit
import qs.settings

// Two windows side by side, at their real size, as the choices would have them.
Hero {
    id: root

    readonly property int gap: NiriFile.windowValue("gaps")
    readonly property int corner: NiriFile.windowValue("corner")
    readonly property bool ring: NiriFile.windowValue("ring")
    readonly property int line: NiriFile.windowValue("width")
    property int used: 0 // the one with the focus

    pictured: true
    caption: [`${gap} px apart`, corner > 0 ? `corners of ${corner} px` : "square corners", ring ? `a ring of ${line} px` : "no ring"].join(" · ")
    aside: "Pole does not change niri's config"

    back: Backdrop {}

    Repeater {
        model: 2

        Rectangle {
            id: window

            required property int index
            readonly property bool focused: root.used === index

            x: index === 0 ? root.width / 2 - root.gap / 2 - width : root.width / 2 + root.gap / 2
            y: Spec.heroPadding + root.gap
            width: root.width * Spec.framePart / 2
            height: root.height - Spec.heroPadding - 2 * Spec.heroBottom - Livery.sizeHeightDefault - 2 * root.gap
            radius: root.corner
            color: Livery.bgGround

            Behavior on x { Morph {} }
            Behavior on y { Morph {} }

            Rectangle {
                anchors.fill: parent
                anchors.margins: -root.line
                radius: root.corner > 0 ? root.corner + root.line : 0
                color: "transparent"
                border.width: root.line
                border.color: NiriFile.ringColor
                visible: root.ring && window.focused
            }
            Item {
                anchors.fill: parent
                anchors.margins: Spec.gap
                clip: true

                Column {
                    width: parent.width
                    spacing: Livery.spaceControls

                    Repeater {
                        model: Spec.deskLines

                        Rectangle {
                            required property real modelData
                            width: parent.width * modelData
                            height: Spec.sampleLine
                            radius: height / 2
                            color: Livery.lineDefault
                        }
                    }
                }
            }
            HoverHandler { onHoveredChanged: if (hovered && NiriFile.windowValue("follows")) root.used = window.index }
            TapHandler { onTapped: root.used = window.index }
        }
    }
}

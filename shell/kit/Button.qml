import QtQuick
import qs

// Does something. Primary is chalk, once per surface, last in its row. A name
// that is only an icon needs a tip.
Control {
    id: root

    property string kind: "secondary" // primary, ghost
    property string text
    property string icon
    property real iconSize: Spec.icon
    property string key
    property string tip
    property string tipKey
    property int size: Livery.sizeHeightDefault // Dense, Default or Touch
    property bool open: false // what it opened is open

    readonly property bool primary: kind === "primary"
    readonly property bool touch: size >= Livery.sizeHeightTouch
    readonly property bool dense: size <= Livery.sizeHeightDense
    readonly property color ink: !enabled ? Livery.textDisabled
        : primary ? Livery.buttonPrimaryText
        : kind === "ghost" && !hovered && !held && !ringed ? Livery.textSecondary
        : Livery.buttonSecondaryText

    // the result, in place: the chequer once
    function finish(): void {
        chequer.play();
    }

    implicitWidth: text === "" ? size : Math.ceil(content.implicitWidth)
        + 2 * (touch ? Spec.buttonPaddingL : dense ? Spec.buttonPaddingS : Spec.buttonPadding)
    implicitHeight: size
    radius: touch ? Livery.radiusControlL : dense ? Livery.radiusControlS : Livery.radiusControl
    Accessible.role: Accessible.Button
    Accessible.name: text || tip

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: {
            if (root.primary && root.enabled)
                return root.held ? Tone.primaryPressed : root.hovered ? Tone.primaryHover : Livery.buttonPrimaryBg;
            if (root.open)
                return Livery.bgHover;
            return root.surface(root.kind === "ghost" ? "transparent" : Livery.buttonSecondaryBg);
        }
        border.width: root.error ? Spec.line : 0
        border.color: Livery.signalCaution
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Livery.spaceIconLabel
        visible: !root.loading

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: root.iconSize
            color: root.ink
            visible: name !== ""
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            font.pixelSize: root.touch ? Spec.buttonTextL : type.size
            font.weight: Spec.partWeight
            color: root.ink
            text: root.text
            visible: text !== ""
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: root.key
            inverse: root.primary && root.enabled
            visible: text !== ""
        }
        Chequer {
            id: chequer
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.chequerStripWidth
            height: Spec.chequerStripHeight
            square: Spec.chequerStripSquare
            radius: Spec.sectorRadius
        }
    }

    Loading {
        anchors.centerIn: parent
        visible: root.loading
        lit: root.primary ? Livery.buttonPrimaryText : Livery.textPrimary
        unlit: root.primary ? Tone.primaryLip : Livery.lineDefault
    }

    Tooltip {
        text: root.tip
        key: root.tipKey
        wanted: root.hovered || root.ringed
    }
}

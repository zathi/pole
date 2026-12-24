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
    readonly property color ink: !enabled ? root.look.textDisabled
        : primary ? root.look.buttonPrimaryText
        : kind === "ghost" && !hovered && !held && !ringed ? root.look.textSecondary
        : root.look.buttonSecondaryText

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
            // no token for the primary under the pointer: the nearest livery has
            if (root.primary && root.enabled)
                return root.held || root.hovered ? root.look.textBody : root.look.buttonPrimaryBg;
            if (root.open)
                return root.look.bgHover;
            return root.surface(root.kind === "ghost" ? "transparent" : root.look.buttonSecondaryBg);
        }
        // on the light of a tile its colour is the ground's, and the line tells it apart
        border.width: root.error || !root.primary && root.kind !== "ghost" && Look.lit(root.look) ? Spec.line : 0
        border.color: root.error ? root.look.signalCaution : root.look.lineHairline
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
            type: Livery.typeBodyPointer
            font.pixelSize: (root.touch ? Spec.buttonTextL : type.size) * grow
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
        lit: root.primary ? root.look.buttonPrimaryText : root.look.textPrimary
        unlit: root.primary ? root.look.textSecondary : root.look.lineDefault
    }

    Tooltip {
        text: root.tip
        key: root.tipKey
        wanted: root.hovered || root.ringed
    }
}

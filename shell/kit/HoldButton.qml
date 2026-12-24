import QtQuick
import qs

// Hold, as a button: it says what to do once it is armed, and fills.
Hold {
    id: root

    implicitWidth: Math.max(Math.ceil(metrics.advanceWidth), label.implicitWidth) + 2 * Spec.buttonPadding
    implicitHeight: Livery.sizeHeightDefault

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.armed || root.held ? root.look.bgDanger : root.hovered ? root.look.bgHover : root.look.bgDanger
    }
    HoldFill {
        anchors.fill: parent
        progress: root.progress
        radius: root.radius
    }
    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeBodyPointer
        font.weight: Spec.partWeight
        // livery: never red text on a hover surface
        color: !root.enabled ? root.look.textDisabled : root.hovered && !root.armed && !root.held ? root.look.textPrimary : root.look.textDanger
        text: root.says
    }
    TextMetrics {
        id: metrics
        font: label.font
        text: root.asks
    }
}

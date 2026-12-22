import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.settings

// The top of a page: its own live object. The caption and the buttons sit on a
// dark ground at the bottom, in every theme.
ClippingRectangle {
    id: root

    property string caption
    property bool shaded: true
    default property alias content: body.data
    property alias buttons: row.data

    implicitHeight: Spec.hero
    radius: Livery.radiusCard
    color: Dark.bgPanel

    // the window moves with it
    DragHandler {
        target: null
        onActiveChanged: if (active) QsWindow.window.startSystemMove()
    }

    Item {
        id: body
        anchors.fill: parent
    }
    Rectangle {
        anchors.fill: parent
        visible: root.shaded
        gradient: Gradient {
            GradientStop { position: Spec.heroShade; color: Qt.alpha(Dark.bgFloat, 0) }
            GradientStop { position: 1; color: Qt.alpha(Dark.bgFloat, Spec.heroShadeOpacity) }
        }
    }
    Label {
        anchors.left: parent.left
        anchors.right: row.left
        anchors.leftMargin: Spec.heroPadding
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: row.verticalCenter
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: Dark.textBody
        elide: Text.ElideRight
        text: root.caption
    }
    Row {
        id: row
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Spec.heroPadding
        height: Livery.sizeHeightDefault
        spacing: Livery.spaceIconLabel
    }
}

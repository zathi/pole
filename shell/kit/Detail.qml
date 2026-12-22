import QtQuick
import Quickshell
import qs

// A name and its value, facing each other, as in a drawer.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property alias name: name.text
    property alias value: value.text
    property bool mono: true // for figures

    width: parent?.width ?? implicitWidth
    implicitWidth: Spec.sliderWidth
    implicitHeight: name.implicitHeight

    Label {
        id: name
        type: Livery.typeCaptionPointer
        color: root.look.textTertiary
    }
    Label {
        id: value
        anchors.right: parent.right
        type: Livery.typeCaptionPointer
        font.family: root.mono ? Livery.typeLabelPointer.family : type.family
        color: root.look.textBody
    }
}

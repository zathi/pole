import QtQuick
import qs

// A name and its value, facing each other, as in a drawer.
Item {
    id: root

    property alias name: name.text
    property alias value: value.text
    property bool mono: true // for figures

    width: parent?.width ?? implicitWidth
    implicitWidth: Spec.sliderWidth
    implicitHeight: name.implicitHeight

    Label {
        id: name
        type: Livery.typeCaptionPointer
        color: Livery.textTertiary
    }
    Label {
        id: value
        anchors.right: parent.right
        type: Livery.typeCaptionPointer
        font.family: root.mono ? Livery.typeLabelPointer.family : type.family
        color: Livery.textBody
    }
}

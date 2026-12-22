import QtQuick
import qs

// How a thing is doing: the point carries the colour, the words say it.
Row {
    id: root

    property color flag: Livery.signalOk
    property alias text: label.text

    spacing: Spec.fieldLabelGap

    Point {
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: Spec.fieldPoint
        implicitHeight: Spec.fieldPoint
        flag: root.flag
    }
    Label {
        id: label
        type: Livery.typeCaptionPointer
        color: Livery.textBody
    }
}

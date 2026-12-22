import QtQuick
import qs

// Text in one of livery's type roles, such as Livery.typeBodyPointer.
Text {
    id: root

    property var type: Livery.typeBodyPointer

    color: Livery.textPrimary
    font.family: type.family
    font.pixelSize: type.size
    font.weight: type.weight
    font.letterSpacing: type.tracking * type.size
    lineHeightMode: Text.FixedHeight
    lineHeight: Math.round(type.lineHeight * type.size)
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
}

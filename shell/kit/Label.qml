import QtQuick
import Quickshell
import qs

// Text in one of livery's type roles, such as Livery.typeBodyPointer.
Text {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var type: Livery.typeBodyPointer
    property real grow: TextSize.of(QsWindow.window)

    color: root.look.textPrimary
    font.family: type.family
    font.pixelSize: type.size * grow
    font.weight: type.weight
    font.letterSpacing: type.tracking * type.size * grow
    lineHeightMode: Text.FixedHeight
    lineHeight: Math.round(type.lineHeight * type.size * grow)
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText
}

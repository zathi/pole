import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit

// What is typed in the launcher or in the clipboard, with its hint while empty.
TextInput {
    id: root

    property string placeholder
    property int size: Kit.Spec.paletteText
    property color faint: Livery.textTertiary // the hint
    property bool served: false // the keys come from another window: see mod/TypeAhead.qml
    onServedChanged: caret()
    Component.onCompleted: caret()
    function caret(): void {
        cursorVisible = served || activeFocus; // Qt makes the caret with the focus
    }

    focus: true
    clip: true
    selectByMouse: true
    color: Livery.textPrimary
    font.family: Livery.typeBodyPointer.family
    font.pixelSize: size * Kit.TextSize.of(QsWindow.window)
    selectionColor: Livery.lineDefault
    selectedTextColor: Livery.textPrimary
    // as tall as the line, or it would hang from its top
    cursorDelegate: Caret { height: root.height; visible: root.activeFocus || root.served }
    Accessible.name: placeholder

    Label {
        x: Kit.Spec.caretWidth
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: root.font.pixelSize
        color: root.faint
        text: root.placeholder
        visible: root.text === ""
    }
}

import QtQuick
import qs.kit
import qs.launcher

// Forgets every copy that is not pinned. Tab brings the keyboard here and back.
HoldButton {
    id: root

    required property Item field

    text: Copies.loose === 1 ? "Clear 1 item" : `Clear ${Copies.loose} items`
    visible: Copies.loose > 0
    onConfirmed: Copies.clear()
    onVisibleChanged: if (!visible) field.forceActiveFocus()
    Keys.onTabPressed: field.forceActiveFocus()
    Keys.onBacktabPressed: field.forceActiveFocus()
}

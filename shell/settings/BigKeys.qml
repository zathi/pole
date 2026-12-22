import QtQuick
import qs
import qs.kit
import qs.settings

// A key, drawn large.
Row {
    id: root

    property string bind

    spacing: Spec.capGap

    Repeater {
        model: root.bind === "" ? [] : Binds.show(root.bind)

        Item {
            required property string modelData

            implicitWidth: cap.implicitWidth * Spec.capScale
            implicitHeight: cap.implicitHeight * Spec.capScale

            Keycap {
                id: cap
                text: parent.modelData
                scale: Spec.capScale
                transformOrigin: Item.TopLeft
            }
        }
    }
}

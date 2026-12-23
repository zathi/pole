import QtQuick
import qs
import qs.kit
import qs.lock

// One of the three pills at the bottom of the lock.
Rectangle {
    id: root

    property var look: Look.lock
    default property alias content: row.data

    implicitWidth: row.implicitWidth + 2 * Spec.pillPadding
    implicitHeight: Spec.pillHeight
    radius: height / 2
    color: root.look.bgFloat
    border.width: 1
    border.color: root.look.lineHairline

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Spec.pillGap
    }
}

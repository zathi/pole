import QtQuick
import qs
import qs.kit
import qs.island

// Pole is hiding what is yours: a hollow ring beside the island, which stays empty.
Item {
    id: root

    property bool open: false

    implicitWidth: 2 * Spec.glancePadding + row.width

    Row {
        id: row
        x: Spec.glancePadding
        height: parent.height
        spacing: Spec.satelliteGap

        PrivacyRing { anchors.verticalCenter: parent.verticalCenter }
        Words {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            text: "Hiding"
            visible: root.open
        }
    }
}

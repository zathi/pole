import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.island

// Someone watches the screen: since when, and with the pointer on it who, and
// the way to them. Only what Pole started can be stopped here.
Item {
    id: root

    property bool open: false
    property bool beside: false // a satellite is as wide as its words
    readonly property bool can: Beside.own || Beside.window !== null

    implicitWidth: 2 * Spec.glancePadding + row.width + (open && can ? Spec.satelliteGap + show.width : 0)

    Row {
        id: row
        x: Spec.glancePadding
        height: parent.height
        spacing: Spec.satelliteGap

        Heartbeat { anchors.verticalCenter: parent.verticalCenter }
        Mono {
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: Math.max(Spec.timer, Spec.typeMin / k)
            font.weight: Spec.clockWeight
            color: Livery.textPrimary
            text: Beside.time
        }
        Words {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.satelliteTitle / 2)
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            elide: Text.ElideRight
            text: Beside.who.toLowerCase()
            visible: root.open && text !== ""
        }
        PrivacyRing {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.beside && Privacy.on
        }
    }
    Button {
        id: show
        x: root.width - width - (root.height - height) / 2
        anchors.verticalCenter: parent.verticalCenter
        size: Livery.sizeHeightDense
        text: Beside.own ? "stop" : "show"
        visible: root.can && (root.open || !root.beside)
        onClicked: Beside.own ? Beside.stop() : Beside.show()
    }
}

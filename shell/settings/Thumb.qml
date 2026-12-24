import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.settings

// One of a few, as a picture of what it does. What you put inside is the picture.
Control {
    id: root

    property string title
    property string text
    property bool chosen: false
    property bool inside: false // of a card
    property real tall: Spec.thumbShape
    property real lying: 0 // how wide the picture is, with the words beside it
    default property alias picture: picture.data

    implicitHeight: picture.y + picture.height + (lying > 0 ? picture.y : foot.height)
    radius: inside ? Livery.radiusControlL : Livery.radiusCard
    Accessible.role: Accessible.RadioButton
    Accessible.name: text === "" ? title : `${title}, ${text}`
    Accessible.checked: chosen

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.surface(root.look.bgControl)
        visible: root.inside
    }
    Lit {
        anchors.fill: parent
        radius: root.radius
        color: root.surface("transparent")
        visible: !root.inside
    }
    ClippingRectangle {
        id: picture
        x: Spec.thumbPadding
        y: Spec.thumbPadding
        width: root.lying > 0 ? root.lying : parent.width - 2 * x
        height: root.tall
        radius: Livery.radiusControlL
        color: root.look.bgControl
    }
    Rectangle {
        anchors.fill: picture
        anchors.margins: root.chosen ? -border.width : 0
        radius: picture.radius - anchors.margins
        color: "transparent"
        border.width: root.chosen ? Spec.pickLine : Spec.line
        border.color: root.chosen ? root.look.signalSelect : root.look.lineHairline
    }
    Item {
        id: foot
        readonly property real inset: Livery.spaceControls + Spec.line
        x: root.lying > 0 ? picture.x + picture.width + inset : inset
        y: root.lying > 0 ? 0 : picture.y + picture.height
        width: parent.width - x - inset
        height: root.lying > 0 ? parent.height : Math.max(root.text === "" ? Spec.thumbFoot : Spec.thumbFootText, words.height + 2 * Spec.rowPadding)

        Column {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - radio.width - Livery.spaceIconLabel

            Label {
                width: parent.width
                elide: Text.ElideRight
                font.weight: Livery.typeTitlePointer.weight
                color: root.chosen || root.hovered ? root.look.textPrimary : root.look.textSecondary
                text: root.title
            }
            Label {
                width: parent.width
                wrapMode: Text.WordWrap
                type: Livery.typeBodyPointer
                color: root.look.textTertiary
                text: root.text
                visible: text !== ""
            }
        }
        Ring {
            id: radio
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.thumbRadio
            flag: root.chosen ? root.look.signalSelect : root.look.textTertiary

            Point {
                anchors.centerIn: parent
                implicitWidth: Spec.point
                implicitHeight: Spec.point
                flag: root.look.signalSelect
                visible: root.chosen
            }
        }
    }
}

import QtQuick
import qs
import qs.kit
import qs.center

// One switch: the round button turns it on and off, and the arrow, when it has a list,
// opens it. A low tile has its name beside the button, a small one is tighter.
Tile {
    id: root

    property string icon
    property string name // for a screen reader; what is seen is text
    property string text
    property bool on: false
    property bool usable: true
    property bool fixed: false // it says how things are, and there is nothing to turn
    property bool listed: false
    property string listName
    property bool opened: false
    property alias arrow: arrow

    readonly property bool wide: width > 2 * height
    readonly property bool small: width < Spec.small
    readonly property int inset: small ? Spec.roundInsetSmall : Spec.roundInset

    signal turned
    signal asked

    Round {
        id: button
        x: root.inset
        y: root.inset
        size: root.small ? Spec.roundSmall : Spec.round
        iconSize: Spec.roundIcon
        icon: root.icon
        name: `${root.name}: ${root.text}`
        on: root.on
        enabled: root.usable
        interactive: !root.fixed
        Accessible.checkable: true
        Accessible.checked: root.on
        onClicked: root.turned()
    }
    Round {
        id: arrow
        anchors.right: parent.right
        anchors.rightMargin: root.small ? Spec.arrowRightSmall : root.wide ? Spec.arrowRightWide : Spec.arrowRight
        y: root.small ? root.inset : button.y + (button.height - height) / 2
        bare: root.small
        icon: "next"
        name: root.listName
        tip: root.listName
        ink: Livery.textPrimary
        visible: root.listed
        onClicked: root.asked()
    }
    Label {
        x: root.wide ? Spec.labelWide : root.small ? Spec.labelLeftSmall : Spec.labelLeft
        y: root.wide ? (parent.height - height) / 2
            : parent.height - height - (root.small ? Spec.labelBottomSmall : Spec.labelBottom)
        width: (root.wide && arrow.visible ? arrow.x - Livery.spaceChip
            : parent.width - (root.small ? Spec.labelRightSmall : Spec.labelRight)) - x
        elide: Text.ElideRight
        type: root.small ? Livery.typeBodyPointer : Livery.typeTitlePointer
        font.weight: Spec.partWeight
        color: root.usable ? Livery.textPrimary : Livery.textSecondary
        text: root.text
    }
}

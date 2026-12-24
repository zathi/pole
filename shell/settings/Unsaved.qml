import QtQuick
import qs
import qs.kit
import qs.settings

// What waits to be saved, once you leave the page it was made on: all of it, from
// every page, at the bottom of the menu.
Item {
    id: root

    property bool icons: false // the menu is folded
    readonly property bool on: Draft.count > 0 && Draft.away
    readonly property string words: Draft.count === 1 ? "1 unsaved change" : `${Draft.count} unsaved changes`
    readonly property string where: [...new Set(Draft.places.map(p => Pages.under(p)?.name ?? Pages.capital(p)))].filter(p => p !== "").join(", ")

    height: on ? card.height + Livery.spaceIconLabel : 0
    opacity: on ? 1 : 0
    visible: opacity > 0
    clip: true
    Behavior on height { Morph {} }
    Behavior on opacity { NumberAnimation { duration: Motion.fade } }
    Accessible.role: Accessible.Grouping
    Accessible.name: words

    Rectangle {
        id: card
        width: parent.width
        height: (root.icons ? small.height : large.height) + 2 * inset
        readonly property int inset: root.icons ? 0 : Spec.menuRow
        radius: Livery.radiusControlL
        color: Livery.bgControl

        Column {
            id: large
            x: card.inset
            y: card.inset
            width: parent.width - 2 * x
            visible: !root.icons

            Row {
                spacing: Livery.spaceIconLabel

                Point {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Spec.point
                    implicitHeight: Spec.point
                }
                Label {
                    width: Math.min(implicitWidth, large.width - Spec.point - parent.spacing)
                    elide: Text.ElideRight
                    font.weight: Livery.typeTitlePointer.weight
                    text: root.words
                }
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeCaptionPointer
                color: Livery.textTertiary
                text: root.where
            }
            Item {
                width: parent.width
                height: Livery.spaceIconLabel
            }
            Row {
                width: parent.width
                spacing: Livery.spaceChip

                Button {
                    width: (parent.width - parent.spacing) / 2
                    kind: "ghost"
                    text: "Discard"
                    onClicked: { root.leave(); Draft.discard(); }
                }
                Button {
                    id: saver
                    width: (parent.width - parent.spacing) / 2
                    kind: "primary"
                    text: "Save"
                    onClicked: { root.leave(); Draft.save(saver); }
                }
            }
        }
        Column {
            id: small
            width: parent.width
            visible: root.icons

            Button {
                id: tick
                width: parent.width
                size: Livery.sizeHeightField
                kind: "primary"
                icon: "done"
                tip: `Save ${root.words}`
                onClicked: { root.leave(); Draft.save(tick); }
            }
            Button {
                width: parent.width
                size: Livery.sizeHeightField
                kind: "ghost"
                icon: "close"
                tip: `Discard ${root.words}`
                onClicked: { root.leave(); Draft.discard(); }
            }
        }
    }

    // the card goes with the change: the keyboard stays in the menu
    function leave(): void {
        parent.forceActiveFocus();
    }
}

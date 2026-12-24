import QtQuick
import qs
import qs.kit
import qs.settings

// One setting in a card, its control on the right, or under the words where a
// narrow card has no room for both. It takes the place of the kit's, which is taller
// and made for a page of one column. A changed one gets a point, which says from what
// to what.
Control {
    id: root

    property string title
    property string text
    property string hint // what text could say and the title already does: not on show
    property bool sub: false // it depends on the one above
    property bool changed: false
    property string delta // "1 → 1.25"
    property bool selected: Pages.found !== "" && Pages.found === title // a search led here
    property int least: text !== "" ? Spec.rowLeastText : sub ? Spec.rowLeastSub : Spec.rowLeast
    default property alias control: slot.data
    property alias lead: first.data // before the words

    readonly property color ink: !enabled ? look.textDisabled : sub ? look.textSecondary : look.textPrimary
    readonly property real start: Livery.spacePanel + (sub ? Spec.rowSub : 0) + (first.width > 0 ? first.width + Livery.spaceControls : 0)
    readonly property real inside: width - start - Livery.spacePanel
    readonly property real wanted: slot.implicitWidth > 0 && slot.visible ? slot.implicitWidth + Livery.spaceControls : 0
    // a second line needs its room sooner, or it breaks at each word
    readonly property bool under: wanted > 0 && inside - wanted < (text !== "" ? Spec.rowWords * title.grow : Math.min(Spec.rowWords, title.implicitWidth))

    width: parent?.width ?? implicitWidth
    implicitHeight: under ? words.implicitHeight + Livery.spaceIconLabel + slot.implicitHeight + 2 * Spec.rowPadding
        : Math.max(least, Math.max(words.implicitHeight, slot.implicitHeight) + 2 * Spec.rowPadding)
    interactive: false
    Accessible.role: Accessible.StaticText
    Accessible.name: root.title
    Accessible.description: root.text || root.hint
    focused: false

    Rectangle {
        anchors.fill: parent
        anchors.margins: Spec.bleed
        radius: Livery.radiusControlL
        color: root.look.bgHover
        visible: root.selected
    }
    Row {
        id: first
        x: Livery.spacePanel
        anchors.verticalCenter: words.verticalCenter
    }
    Column {
        id: words
        x: root.start
        y: root.under ? Spec.rowPadding : (parent.height - height) / 2
        width: root.inside - (root.under ? 0 : root.wanted)
        spacing: Spec.line

        Row {
            id: name
            width: parent.width
            spacing: Livery.spaceIconLabel

            Point {
                id: point
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Spec.point
                implicitHeight: Spec.point
                flag: root.error ? root.look.signalCaution : root.look.textPrimary
                visible: root.changed || root.error
            }
            Label {
                id: title
                width: Math.min(implicitWidth, parent.width - (point.visible ? point.width + parent.spacing : 0))
                type: Livery.typeTitlePointer
                font.weight: root.sub ? Livery.typeBodyPointer.weight : type.weight
                wrapMode: Text.WordWrap
                color: root.ink
                text: root.title
            }
            HoverHandler { id: over }
            Tooltip {
                parent: name
                text: root.changed ? root.delta : ""
                wanted: over.hovered
            }
        }
        Label {
            width: parent.width
            type: Livery.typeBodyPointer
            color: root.enabled ? root.look.textTertiary : root.look.textDisabled
            wrapMode: Text.WordWrap
            text: root.text
            visible: text !== ""
        }
    }
    Row {
        id: slot
        x: root.under ? root.start : parent.width - width - Livery.spacePanel
        y: root.under ? parent.height - height - Spec.rowPadding : (parent.height - height) / 2
        spacing: Livery.spaceControls
        visible: !root.loading && children.length > 0
    }
    Loading {
        anchors.right: parent.right
        anchors.rightMargin: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        visible: root.loading
    }
}

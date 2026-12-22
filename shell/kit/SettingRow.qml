import QtQuick
import qs

// One setting, its control on the right. A changed one gets a point and says
// from what to what. Give it opens: true when the row itself goes somewhere.
Control {
    id: root

    property string title
    property string text
    property bool changed: false
    property string delta // "1 → 1.25"
    property bool opens: false
    property bool selected: false
    default property alias control: slot.data

    readonly property color ink: enabled ? root.look.textPrimary : root.look.textDisabled

    width: parent?.width ?? implicitWidth
    implicitWidth: words.implicitWidth + side.implicitWidth + Livery.spacePanel + 2 * Spec.rowPaddingX
    implicitHeight: Math.max(words.implicitHeight, side.implicitHeight) + 2 * Spec.rowPaddingY
    radius: Livery.radiusControlS
    interactive: opens
    focused: false

    Item {
        anchors.fill: parent
        anchors.margins: Spec.rowInset
        visible: root.opens

        Rectangle {
            anchors.fill: parent
            radius: root.radius
            color: root.selected && !root.held ? root.look.bgHover : root.surface("transparent")
        }
        FocusRing {
            on: root.opens && root.activeFocus && Modality.keys
            around: root.radius
        }
    }

    Column {
        id: words
        x: Spec.rowPaddingX
        width: parent.width - 2 * x - side.width - (side.width > 0 ? Livery.spacePanel : 0)
        anchors.verticalCenter: parent.verticalCenter
        spacing: Spec.rowTextGap

        Row {
            spacing: Livery.spaceIconLabel

            Point {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Spec.fieldPoint
                implicitHeight: Spec.fieldPoint
                visible: root.changed
            }
            Label {
                type: Livery.typeTitlePointer
                color: root.ink
                text: root.title
            }
        }
        Label {
            width: parent.width
            type: Livery.typeCaptionPointer
            color: root.enabled ? root.look.textTertiary : root.look.textDisabled
            wrapMode: Text.WordWrap
            text: root.text
            visible: text !== ""
        }
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.rightMargin: Spec.rowPaddingX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceControls

        Chip {
            anchors.verticalCenter: parent.verticalCenter
            text: root.delta
            visible: root.changed && text !== ""
        }
        Loading {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.loading
        }
        Row {
            id: slot
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.loading && children.length > 0
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            flag: root.error ? root.look.signalCaution : root.look.signalSelect
            visible: root.error || root.selected
        }
    }
}

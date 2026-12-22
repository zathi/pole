import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// One result. Only the selected one keeps its app icon in colour and shows its key.
Control {
    id: root

    property var result
    property string query
    property bool selected: false
    property bool marked: false // something else draws the mark of the selected one
    property bool near: true // in view, or about to be
    property bool seen: false
    onNearChanged: if (near) seen = true
    Component.onCompleted: if (near) seen = true
    property string number // its key while ctrl is down, or ""
    readonly property bool armed: hold.item?.armed ?? false

    // ← and → on a setting; true when they did something with it
    function turn(up: bool, small: bool): bool {
        const dial = result.dial;
        if (!dial)
            return false;
        if (dial.turn)
            dial.turn(up);
        else if (!dial.step(up, small))
            slider.item.nudge(up ? slider.item.step : -slider.item.step); // at an end: the kerb
        return true;
    }
    function letGo(): void {
        slider.item?.letGo();
        if (hold.item)
            hold.item.keyDown = false;
    }
    // ↵ on something that cannot be undone: arms it, then holds it
    function press(): void {
        hold.item.keyDown = true;
        hold.item.clicked();
    }
    onSelectedChanged: if (!selected) { letGo(); hold.item?.disarm(); }

    implicitHeight: result.picture ? Spec.imageRow : Kit.Spec.paletteRow
    focused: false
    Accessible.role: Accessible.ListItem
    Accessible.name: result.text
    Accessible.selected: selected

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.marked ? (root.held ? Dark.bgGroup : "transparent")
            : root.selected && !root.held ? Dark.bgHover : root.surface("transparent")
    }

    Item {
        id: picture
        x: Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        width: root.result.picture ? Spec.imageWidth : Spec.icon
        height: root.result.picture ? Spec.imageHeight : Spec.icon

        // they are large, and there can be many: read only once in view
        Loader {
            anchors.fill: parent
            active: root.result.picture !== undefined && root.seen
            sourceComponent: ClippingRectangle {
                radius: Spec.imageRadius
                color: Dark.bgGroup

                Image {
                    anchors.fill: parent
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 2 * Spec.imageWidth
                    source: "file://" + root.result.picture.split("/").map(encodeURIComponent).join("/")
                }
            }
        }

        AppIcon {
            anchors.fill: parent
            name: root.result.app ?? ""
            coloured: root.selected
            visible: name !== ""
        }
        Icon {
            anchors.centerIn: parent
            name: root.result.icon ?? ""
            color: root.selected ? Dark.textPrimary : Dark.textSecondary
            visible: name !== ""
        }
    }
    Match {
        id: title
        anchors.left: picture.right
        anchors.leftMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, tail.x - x - Livery.spaceControls)
        elide: Text.ElideRight
        color: root.selected || root.hovered ? Dark.textPrimary : Dark.textBody
        plain: root.result.text
        query: root.query
    }
    Label {
        anchors.left: title.right
        anchors.leftMargin: Livery.spaceControls
        anchors.right: tail.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeCaptionPointer
        color: Dark.textTertiary
        elide: Text.ElideRight
        text: root.result.dial?.where() ?? root.result.sub ?? ""
        visible: width > 0
    }

    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceControls

        Loader {
            id: slider
            anchors.verticalCenter: parent.verticalCenter
            active: root.result.dial?.value !== undefined
            visible: active
            sourceComponent: Slider {
                implicitWidth: Spec.control
                ground: root.selected ? Dark.bgHover : Dark.bgFloat
                activeFocusOnTab: false
                step: 5
                value: root.result.dial.value()
                onMoved: to => root.result.dial.set(to)
                // the field keeps the keyboard
                onActiveFocusChanged: if (activeFocus) root.focusItem.forceActiveFocus()
            }
        }
        Loader {
            anchors.verticalCenter: parent.verticalCenter
            active: root.result.dial?.turn !== undefined
            visible: active
            sourceComponent: Toggle {
                focusItem: root.focusItem
                focused: false
                on: root.result.dial.on()
                onToggled: on => root.result.dial.turn(on)
            }
        }
        Loader {
            id: hold
            anchors.verticalCenter: parent.verticalCenter
            active: root.result.hold ?? false
            visible: active && root.selected
            sourceComponent: HoldButton {
                focusItem: root.focusItem
                focused: false
                implicitHeight: Livery.sizeHeightDense
                text: root.result.text
                onConfirmed: root.confirmed()
            }
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel
            visible: (root.result.state ?? "") !== ""

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Dark.textPrimary
                visible: root.result.live ?? false
            }
            Label {
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Dark.textTertiary
                text: root.result.state ?? ""
            }
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Kit.Spec.fieldPoint
            implicitHeight: Kit.Spec.fieldPoint
            flag: Dark.signalSelect
            visible: root.selected || root.result.dial !== undefined // controls keep their place
            opacity: root.selected ? 1 : 0
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: root.number || "↵"
            visible: root.number !== "" || (root.selected && !root.result.dial)
        }
    }

    signal confirmed
}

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
    property bool chosen: false // opened: on the inverse ground, on its way out
    property bool large: false // a row of a tile
    property bool onTile: large // what it is on has light
    property bool marks: false // it draws its own mark, where nothing else does
    property string number // its key while ctrl is down, or ""
    readonly property color faint: chosen ? Livery.textInverse : large ? Livery.textSecondary : Livery.textTertiary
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
    // what is typed next, or going elsewhere, takes back what was armed
    function rest(): void {
        letGo();
        hold.item?.disarm();
    }
    onSelectedChanged: if (!selected) rest()
    onQueryChanged: rest()

    radius: large ? Livery.radiusControlL : Livery.radiusControl
    implicitHeight: large ? Spec.tileRow : result.picture ? Spec.imageRow : Kit.Spec.paletteRow
    focused: false
    Accessible.role: Accessible.ListItem
    Accessible.name: result.text
    Accessible.selected: selected

    RowMark {
        anchors.fill: parent
        onTile: root.onTile
        radius: root.radius
        // the mark of the selected one is under this
        color: root.held && !root.chosen ? (root.onTile ? Livery.bgControl : Livery.bgGroup)
            : root.marks && root.selected ? Livery.bgHover : "transparent"
    }

    Item {
        id: picture
        x: root.large ? Livery.spaceIconLabel : Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        width: root.large ? Spec.tileWell : root.result.picture ? Spec.imageWidth : Spec.icon
        height: root.large ? Spec.tileWell : root.result.picture ? Spec.imageHeight : Spec.icon

        Rectangle {
            anchors.fill: parent
            radius: Livery.radiusControl
            color: Livery.bgControl
            visible: root.large && !root.chosen
        }

        Loader {
            anchors.fill: parent
            active: root.result.picture !== undefined
            sourceComponent: ClippingRectangle {
                radius: Spec.imageRadius
                color: root.onTile ? Livery.bgControl : Livery.bgGroup

                Image {
                    anchors.fill: parent
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 2 * Spec.imageWidth
                    source: Thumbs.of(root.result.picture)
                }
            }
        }

        AppIcon {
            anchors.fill: parent
            anchors.margins: root.large ? (Spec.tileWell - Spec.icon) / 2 : 0
            name: root.result.app ?? ""
            coloured: root.selected
            visible: name !== ""
        }
        Icon {
            anchors.centerIn: parent
            name: root.result.icon ?? ""
            size: root.large ? Spec.tileGlyph : Kit.Spec.icon
            color: root.chosen ? Livery.textInverse : root.selected ? Livery.textPrimary : Livery.textSecondary
            visible: name !== ""
        }
    }
    Match {
        id: title
        anchors.left: picture.right
        anchors.leftMargin: root.large ? Spec.tileRowGap : Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        type: root.large ? Livery.typeBodyTouch : Livery.typeBodyPointer
        width: Math.min(implicitWidth, tail.x - x - Livery.spaceControls)
        elide: Text.ElideRight
        color: root.chosen ? Livery.textInverse : root.selected || root.hovered ? Livery.textPrimary : Livery.textBody
        plain: root.result.text
        query: root.chosen ? "" : root.query // its letters have a colour of their own
    }
    Label {
        anchors.left: title.right
        anchors.leftMargin: Livery.spaceControls
        anchors.right: tail.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        type: root.large ? Livery.typeBodyPointer : Livery.typeBodyPointer
        color: root.faint
        elide: Text.ElideRight
        text: root.result.dial?.where() ?? root.result.sub ?? ""
        visible: width > 0
    }

    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: root.large ? Livery.spaceControls : Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceControls

        Loader {
            id: slider
            anchors.verticalCenter: parent.verticalCenter
            active: root.result.dial?.value !== undefined
            visible: active
            sourceComponent: Slider {
                implicitWidth: Spec.control
                ground: root.selected ? Livery.bgHover : !root.onTile ? Livery.bgFloat
                    : Livery.theme === "light" ? Livery.bgPanel : Kit.Spec.lit ? Livery.bgControl : Livery.bgGroup
                activeFocusOnTab: false
                step: 5
                value: root.result.dial.value()
                high: root.result.dial.high ?? to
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
                flag: root.chosen ? Livery.textInverse : Livery.textPrimary
                visible: root.result.live ?? false
            }
            Label {
                type: Livery.typeLabelPointer
                font.pixelSize: Kit.Spec.monoField * grow
                font.letterSpacing: 0
                color: root.faint
                text: root.result.state ?? ""
            }
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: root.large ? Kit.Spec.point : Kit.Spec.fieldPoint
            implicitHeight: implicitWidth
            flag: Livery.signalSelect
            visible: root.selected || root.result.dial !== undefined // controls keep their place
            opacity: root.selected && !root.chosen ? 1 : 0
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: root.number || "↵"
            opacity: root.chosen ? 0 : 1
            visible: root.number !== "" || (root.selected && !root.result.dial)
        }
    }

    signal confirmed
}

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.panels as Panels
import qs.pills

// Every background app on a key: the ones on the pill in an open bracket, the
// others on a tile of their own. Drag one across, or press p, to move it.
Panels.Sheet {
    id: root

    readonly property var items: [...Pins.pinned, ...Pins.others]
    readonly property int count: Pins.pinned.length
    property SystemTrayItem hovered: null
    property SystemTrayItem dragged: null
    readonly property SystemTrayItem told: dragged ?? hovered ?? (roving.ringed ? items[roving.index] ?? null : null)

    function toggle(item: SystemTrayItem): void {
        if (Pins.pinned.includes(item))
            Pins.unpin(item);
        else if (!Pins.pin(item)) {
            kerb.step();
            settle.restart();
        }
    }
    function use(item: SystemTrayItem, key: Item): void {
        if (item.onlyMenu)
            return ask(item, key);
        item.activate();
        Shared.hide("background apps");
    }
    function ask(item: SystemTrayItem, key: Item): void {
        menu.parent = key;
        menu.ask(item);
    }
    // where a key was let go: on a pinned one, on the free end of the pill, or below
    function drop(item: SystemTrayItem, at: point): void {
        const slot = Math.floor(at.x / (Spec.key + Livery.spaceControls));
        const onPill = at.y >= 0 && at.y <= Spec.key && at.x >= 0;
        kerb.release();
        if (!onPill)
            Pins.unpin(item);
        else if (Pins.pinned[slot])
            Pins.pinned.includes(item) || Pins.full ? Pins.swap(item, Pins.pinned[slot]) : Pins.pin(item);
        else
            Pins.pin(item);
    }

    edge: Qt.BottomEdge
    width: Spec.panelWidth
    height: column.implicitHeight
    focus: open
    onOpenChanged: if (open) roving.forceActiveFocus()
    Component.onCompleted: roving.forceActiveFocus()
    Keys.onEscapePressed: Shared.hide("background apps")

    // one tab stop: arrows go through every key, up and down by row
    Roving {
        id: roving
        anchors.fill: parent
        count: root.items.length
        claim: key => {
            const by = key === Qt.Key_Down ? 1 : key === Qt.Key_Up ? -1 : 0;
            if (key === Qt.Key_P && root.items[index]) {
                root.toggle(root.items[index]);
                return true;
            }
            if (!by || count === 0)
                return false;
            // the pill is a row of its own above the grid
            const n = root.count;
            const to = index < n ? (by > 0 ? Math.min(n + index, count - 1) : index)
                : index - n + by * Spec.columns < 0 ? Math.min(index - n, n - 1) : index + by * Spec.columns;
            if (to >= 0 && to < count)
                index = to;
            const key_ = others.itemAt(index - n);
            if (key_)
                scroll.show(key_);
            return true;
        }
        onPicked: i => root.use(root.items[i], i < root.count ? pinned.itemAt(i) : others.itemAt(i - root.count))
        onCountChanged: index = Math.max(0, Math.min(index, count - 1))

        Column {
            id: column
            width: parent.width
            spacing: Panels.Spec.gap

            Part {
                SmallLabel { text: "On the pill" }

                Item {
                    width: parent.width
                    height: Spec.key

                    Bracket {
                        height: parent.height
                    }
                    Row {
                        id: pill
                        x: Livery.spacePanel
                        spacing: Livery.spaceControls

                        Repeater {
                            id: pinned
                            model: ScriptModel { values: Pins.pinned }

                            Key {
                                required property SystemTrayItem modelData
                                required property int index
                                item: modelData
                                focused: roving.ringed && roving.index === index
                            }
                        }
                    }
                    Label {
                        x: Livery.spacePanel
                        anchors.verticalCenter: parent.verticalCenter
                        type: Livery.typeBodyPointer
                        color: Livery.textTertiary
                        text: "Drag an app here"
                        visible: Pins.pinned.length === 0 && Tray.items.length > 0
                    }
                    Kerb {
                        id: kerb
                        x: pill.x + pill.width + Livery.spaceChip
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Timer {
                        id: settle
                        interval: Kit.Spec.kerbWheelHold
                        onTriggered: kerb.release()
                    }
                }
            }
            Part {
                SmallLabel { text: "Background apps" }

                Item {
                    width: parent.width
                    height: Math.max(Spec.key, scroll.height)

                    ScrollArea {
                        id: scroll
                        x: Livery.spacePanel // under the ones on the pill
                        width: grid.width
                        height: Math.min(contentHeight, Spec.rows * (Spec.key + Livery.spaceControls) - Livery.spaceControls)
                        contentHeight: grid.implicitHeight
                        clip: interactive

                        Grid {
                            id: grid
                            width: Spec.columns * (Spec.key + Livery.spaceControls) - Livery.spaceControls
                            columns: Spec.columns
                            spacing: Livery.spaceControls

                            Repeater {
                                id: others
                                model: ScriptModel { values: Pins.others }

                                Key {
                                    required property SystemTrayItem modelData
                                    required property int index
                                    item: modelData
                                    focused: roving.ringed && roving.index === root.count + index
                                }
                            }
                        }
                    }
                    Label {
                        anchors.centerIn: parent
                        type: Livery.typeBodyPointer
                        color: Livery.textTertiary
                        text: !Tray.available ? Tray.why : Tray.items.length === 0 ? "No background apps" : "All of them are on the pill"
                        visible: Pins.others.length === 0
                    }
                }

                Item {
                    width: parent.width
                    height: hint.implicitHeight

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - hint.width - Livery.spaceControls
                        elide: Text.ElideRight
                        type: Livery.typeBodyPointer
                        color: Livery.textSecondary
                        text: !root.told ? "" : [Tray.label(root.told), root.told.tooltipDescription].filter(t => t).join(" · ")
                    }
                    KeyHint {
                        id: hint
                        anchors.right: parent.right
                        keys: ["P"]
                        text: root.told && Pins.pinned.includes(root.told) ? "Remove from pill" : "Add to pill"
                        visible: root.told !== null
                    }
                }
            }
        }
    }

    // one of the two tiles, with what is in it from the top
    component Part: TileSurface {
        default property alias rows: inside.data

        width: parent.width
        height: inside.height + 2 * Livery.spacePanel

        Column {
            id: inside
            x: Livery.spacePanel
            y: Livery.spacePanel
            width: parent.width - 2 * x
            spacing: Livery.spaceControls
        }
    }

    TrayMenu { id: menu }

    // follows the pointer while an app is dragged
    AppIcon {
        id: ghost
        source: root.dragged?.icon ?? ""
        visible: root.dragged !== null
    }

    component Key: Control {
        id: key

        property SystemTrayItem item
        readonly property string state_: item ? Tray.state(item) : "passive"

        implicitWidth: Spec.key
        implicitHeight: Spec.key
        radius: Livery.radiusControl
        focusItem: roving
        opacity: root.dragged === item ? 0 : 1
        Accessible.role: Accessible.Button
        Accessible.name: item ? Tray.label(item) : ""
        onClicked: root.use(item, key)
        onHoveredChanged: {
            if (hovered)
                root.hovered = item;
            else if (root.hovered === item)
                root.hovered = null;
        }

        Rectangle {
            anchors.fill: parent
            radius: key.radius
            color: Livery.lineDefault
            visible: !key.held
        }
        Rectangle {
            width: parent.width
            height: parent.height - (key.held ? 0 : Spec.keyLip)
            radius: key.radius
            color: key.surface(Livery.keyBg)
            // a key has the colour of a tile with light on it
            border.width: Look.lit(Livery) ? Kit.Spec.line : 0
            border.color: Livery.lineDefault
        }
        AppIcon {
            anchors.centerIn: parent
            source: key.item?.icon ?? ""
        }
        Point {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - Spec.keyPoint
            implicitWidth: Spec.tickFocused
            implicitHeight: Spec.tickFocused
            on: key.state_ !== "passive"
            flag: key.state_ === "attention" ? Livery.signalCaution : Livery.textPrimary
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: {
                Modality.keys = false;
                root.ask(key.item, key);
            }
        }
        DragHandler {
            id: drag
            target: null
            onActiveChanged: {
                if (active) {
                    root.dragged = key.item;
                    return;
                }
                const item = root.dragged;
                root.dragged = null;
                if (item)
                    root.drop(item, pill.mapFromItem(key, centroid.position));
            }
            onCentroidChanged: {
                if (!active)
                    return;
                const at = ghost.parent.mapFromItem(key, centroid.position);
                ghost.x = at.x - ghost.width / 2;
                ghost.y = at.y - ghost.height / 2;
                // a fourth over the free end of a full pill
                const over = pill.mapFromItem(key, centroid.position);
                if (Pins.full && !Pins.pinned.includes(key.item) && over.y >= 0 && over.y <= Spec.key && over.x > pill.width)
                    kerb.push(over.x - pill.width);
                else
                    kerb.release();
            }
        }
    }
}

import QtQuick
import Quickshell
import qs

// Finds and runs anything. source is a function: what was typed in, results out,
// each { text, icon, group, shortcut, where, run }. With nothing typed it should
// return recent things first, never nothing. Esc only closes: what was typed,
// the caret and the selected result are there next time.
Modal {
    id: root

    property var source: query => []
    property bool loading: false // a slow source is still looking
    property int current: 0
    property alias query: input.text
    readonly property var results: source(query)

    signal chosen(var result)

    function run(i: int): void {
        const result = results[i];
        if (!result)
            return;
        close();
        chosen(result);
        result.run?.();
    }

    function move(by: int): void {
        if (results.length === 0)
            return;
        current = (current + by + results.length) % results.length;
        list.show(rows.itemAt(current));
    }

    x: Math.round((parent.width - width) / 2)
    y: Math.round(parent.height * Spec.paletteTop)
    z: Livery.layerOverlay
    width: Math.min(Spec.paletteWidth, parent.width - 2 * Livery.spacePanel)
    onQueryChanged: current = 0

    enter: Transition { Morph { property: "opacity"; from: 0; to: 1 } }
    exit: Transition { Morph { property: "opacity"; from: 1; to: 0 } }

    background: Surface { elevation: Livery.elevationOverlay }

    contentItem: Column {
        Item {
            width: parent.width
            height: Spec.paletteField

            Icon {
                id: glass
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: root.look.textTertiary
            }
            Label {
                anchors.left: input.left
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: Spec.paletteText * TextSize.of(QsWindow.window)
                color: root.look.textTertiary
                text: "Search or run a command"
                visible: input.text === ""
            }
            TextInput {
                id: input
                anchors.left: glass.right
                anchors.right: tail.left
                anchors.margins: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                focus: true
                activeFocusOnTab: true
                clip: true
                selectByMouse: true
                color: root.look.textPrimary
                font.family: Livery.typeBodyPointer.family
                font.pixelSize: Spec.paletteText * TextSize.of(QsWindow.window)
                selectionColor: root.look.lineDefault
                selectedTextColor: root.look.textPrimary
                cursorDelegate: Caret {}
                Accessible.name: "Search or run a command"
                Keys.onUpPressed: root.move(-1)
                Keys.onDownPressed: root.move(1)
                Keys.onReturnPressed: root.run(root.current)
                Keys.onEnterPressed: root.run(root.current)
            }
            Row {
                id: tail
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Livery.spaceControls

                Loading {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.loading
                }
                Keycap { text: "Esc" }
            }
        }
        Rectangle {
            width: parent.width
            height: Spec.line
            color: root.look.lineSubtle
        }

        ScrollArea {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 2 * Spec.menuPadding + 2 * Spec.paletteLabel
                + Spec.menuVisible * (Spec.paletteRow + Spec.menuGap))
            contentHeight: column.implicitHeight + 2 * Spec.menuPadding

            Column {
                id: column
                x: Spec.menuPadding
                y: Spec.menuPadding
                width: list.width - 2 * x
                spacing: Spec.menuGap

                Repeater {
                    id: rows
                    model: root.results

                    Column {
                        id: slot

                        required property int index
                        required property var modelData
                        readonly property bool first: (modelData.group ?? "") !== (root.results[index - 1]?.group ?? "")

                        width: column.width
                        spacing: Spec.menuGap

                        SmallLabel {
                            x: Spec.menuItemPadding
                            height: Spec.paletteLabel
                            text: slot.modelData.group ?? ""
                            visible: slot.first
                        }
                        Entry {
                            width: parent.width
                            height: Spec.paletteRow
                            radius: Livery.radiusControl
                            focusItem: input
                            focused: false
                            text: slot.modelData.text
                            query: root.query
                            icon: slot.modelData.icon ?? ""
                            detail: slot.modelData.shortcut ? "" : slot.modelData.where ?? ""
                            shortcut: slot.modelData.shortcut ?? []
                            selected: slot.index === root.current
                            onClicked: root.run(slot.index)
                        }
                    }
                }

                Label {
                    x: Spec.menuItemPadding
                    height: Spec.paletteRow
                    color: root.look.textTertiary
                    text: "Searching"
                    visible: root.loading && root.results.length === 0
                }
                Column {
                    width: parent.width
                    topPadding: Spec.paletteFooterGap
                    bottomPadding: Spec.paletteFooterGap
                    spacing: Livery.spaceIconLabel
                    visible: !root.loading && root.results.length === 0

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: root.look.textBody
                        text: `No results for “${root.query}”`
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        type: Livery.typeCaptionPointer
                        color: root.look.textTertiary
                        text: "Try fewer letters"
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: Spec.line
            color: root.look.lineSubtle
        }
        Row {
            leftPadding: Livery.spacePanel
            height: Spec.paletteFooter
            spacing: Spec.paletteFooterGap

            Repeater {
                model: [{ keys: ["↑", "↓"], text: "Move" }, { keys: ["↵"], text: "Open" }, { keys: ["Esc"], text: "Close" }]

                KeyHint {
                    required property var modelData
                    anchors.verticalCenter: parent?.verticalCenter
                    keys: modelData.keys
                    text: modelData.text
                }
            }
        }
    }
}

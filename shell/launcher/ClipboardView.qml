import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// What the island shows while it is the clipboard: the launcher's shape and rows.
FocusScope {
    id: root

    property string picked // the selected copy's id; "" is the first
    readonly property string looking: Search.plain(input.text.trim())
    readonly property var copies: {
        const fits = Copies.all.filter(c => looking === "" || Search.plain(c.kind === "image" ? "image" : c.text).includes(looking));
        return [...fits.filter(c => c.pinned), ...fits.filter(c => !c.pinned)];
    }
    readonly property int current: Math.max(0, copies.findIndex(c => c.id === picked))
    readonly property var copy: copies[current] ?? null

    signal done

    function pick(i: int): void {
        picked = copies[i].id;
        list.show(rows.itemAt(i));
    }
    function move(by: int): void {
        if (copies.length > 0)
            pick((current + by + copies.length) % copies.length);
    }
    function paste(copy: var): void {
        done();
        if (copy.kind === "image")
            Paster.copyImage(Copies.pathOf(copy));
        else
            Paster.copy(copy.text);
        if (Options.pastes)
            Paster.paste();
    }
    // the one below takes the selection
    function remove(): void {
        const next = copies[current + 1] ?? copies[current - 1];
        Copies.remove(copy);
        picked = next?.id ?? "";
    }

    focus: true
    implicitHeight: column.implicitHeight

    Column {
        id: column
        width: parent.width

        Item {
            width: parent.width
            height: Kit.Spec.paletteField

            Icon {
                id: glyph
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "clipboard"
                color: Livery.textTertiary
            }
            QueryInput {
                id: input
                anchors.left: glyph.right
                anchors.right: count.left
                anchors.margins: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                placeholder: "Search clipboard"
                onTextChanged: root.picked = ""

                Keys.onPressed: event => {
                    Modality.keys = true;
                    const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
                    event.accepted = true;

                    if (event.key === Qt.Key_Up)
                        root.move(-1);
                    else if (event.key === Qt.Key_Down)
                        root.move(1);
                    else if ((event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) && clear.visible)
                        clear.forceActiveFocus(Qt.TabFocusReason);
                    else if (enter && root.copy && !event.isAutoRepeat)
                        root.paste(root.copy);
                    // while there is text after the caret, del is the field's
                    else if (event.key === Qt.Key_Delete && root.copy && cursorPosition === length && selectedText === "")
                        root.remove();
                    // p alone is a letter to look for
                    else if (event.key === Qt.Key_P && event.modifiers & Qt.ControlModifier && root.copy)
                        Copies.pin(root.copy);
                    else
                        event.accepted = false;
                }
            }
            Label {
                id: count
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.copies.length === 1 ? "1 item" : `${root.copies.length} items`
                visible: root.copies.length > 0
            }
        }
        Rectangle {
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }

        ScrollArea {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
                + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            contentHeight: body.implicitHeight + 2 * Kit.Spec.menuPadding

            Column {
                id: body
                x: Kit.Spec.menuPadding
                y: Kit.Spec.menuPadding
                width: list.width - 2 * x
                spacing: Kit.Spec.menuGap

                Label {
                    x: Kit.Spec.menuItemPadding
                    height: Kit.Spec.paletteRow
                    color: Livery.textBody
                    text: !Copies.available ? Copies.why
                        : Copies.all.length === 0 ? "Nothing copied yet" : `No matches for “${input.text.trim()}”`
                    visible: root.copies.length === 0
                }
                Repeater {
                    id: rows
                    model: root.copies

                    Column {
                        id: slot

                        required property int index
                        required property var modelData

                        width: body.width
                        spacing: Kit.Spec.menuGap

                        SmallLabel {
                            x: Kit.Spec.menuItemPadding
                            height: Kit.Spec.paletteLabel
                            text: slot.modelData.pinned ? "Pinned" : "Recent"
                            visible: root.copies[0].pinned && slot.modelData.pinned !== root.copies[slot.index - 1]?.pinned
                        }
                        CopyRow {
                            width: parent.width
                            focusItem: input
                            copy: slot.modelData
                            query: input.text.trim()
                            selected: slot.index === root.current
                            onClicked: root.paste(slot.modelData)
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        Item {
            width: parent.width
            height: Kit.Spec.paletteFooter

            Row {
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.paletteFooterGap

                KeyHint { keys: ["↵"]; text: Options.pastes ? "Paste" : "Copy"; visible: root.copy !== null }
                KeyHint { keys: ["Del"]; text: "Remove"; visible: root.copy !== null }
                KeyHint { keys: ["Ctrl", "P"]; text: root.copy?.pinned ? "Unpin" : "Pin"; visible: root.copy !== null }
                KeyHint { keys: ["Esc"]; text: "Close" }
            }
            HoldButton {
                id: clear
                anchors.right: parent.right
                anchors.rightMargin: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: Livery.sizeHeightDense
                text: Copies.loose === 1 ? "Clear 1 item" : `Clear ${Copies.loose} items`
                visible: Copies.loose > 0
                onConfirmed: Copies.clear()
                onVisibleChanged: if (!visible) input.forceActiveFocus()
                Keys.onTabPressed: input.forceActiveFocus()
                Keys.onBacktabPressed: input.forceActiveFocus()
            }
        }
    }
}

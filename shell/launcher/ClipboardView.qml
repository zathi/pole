import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The clipboard: what is listed, what is selected and what the keys do. How it looks is
// in ListCopies.qml, the launcher's shape and rows, or in TileCopies.qml, its tiles.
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

    readonly property alias field: input
    readonly property string message: !Copies.available ? Copies.why
        : Copies.all.length === 0 ? "Nothing copied yet" : `No matches for “${input.text.trim()}”`
    readonly property string count: copies.length === 1 ? "1 item" : `${copies.length} items`

    signal went(int i) // to a copy: keep it in view
    signal done

    function pick(i: int): void {
        picked = copies[i].id;
        went(i);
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
    implicitHeight: look.implicitHeight

    QueryInput {
        id: input
        parent: look.item?.slot ?? root // where this look has its field
        onParentChanged: {
            if (!parent || !look)
                return; // it is closing
            look.focus = true; // a loader is a focus scope
            focus = true;
        }
        anchors.left: parent?.left
        anchors.right: parent?.right
        anchors.verticalCenter: parent?.verticalCenter
        placeholder: "Search clipboard"
        size: Options.tiles ? Spec.tileField : Kit.Spec.paletteText
        faint: Options.tiles ? Livery.textSecondary : Livery.textTertiary
        onTextChanged: root.picked = ""

        Keys.onPressed: event => {
            Modality.keys = true;
            const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
            event.accepted = true;

            if (event.key === Qt.Key_Up)
                root.move(-1);
            else if (event.key === Qt.Key_Down)
                root.move(1);
            else if ((event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) && look.item.clear.visible)
                look.item.clear.forceActiveFocus(Qt.TabFocusReason);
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

    Loader {
        id: look
        width: parent.width
        sourceComponent: Options.tiles ? tiles : list
    }
    Component {
        id: list
        ListCopies { view: root }
    }
    Component {
        id: tiles
        TileCopies { view: root }
    }
}

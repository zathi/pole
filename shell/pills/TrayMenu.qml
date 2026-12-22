import QtQuick
import QtQuick.Templates as T
import Quickshell
import Quickshell.Services.SystemTray
import qs.kit
import qs.pills

// What an app in the background offers, drawn as a livery menu: its own items,
// then Pole's. An item with more inside opens in the same place.
Menu {
    id: root

    property SystemTrayItem item
    property var inside: [] // the items opened on the way in
    readonly property bool pinned: Pins.pinned.includes(item)

    readonly property var rows: {
        const deepest = inside[inside.length - 1];
        const from = deepest ? deeper.instances.find(o => o.menu === deepest) : opener;
        const own = (from?.children.values ?? []).map(entry => entry.isSeparator ? { separator: true } : {
            entry,
            text: entry.text,
            icon: entry.checkState === Qt.Checked ? "done" : entry.hasChildren ? "next" : "",
            disabled: !entry.enabled
        });
        if (inside.length > 0)
            return [{ text: "back", icon: "previous", back: true }, { separator: true }, ...own];
        const ours = { text: pinned ? "remove from pill" : "add to pill", pin: true, disabled: !pinned && Pins.full };
        return own.length > 0 ? [...own, { separator: true }, ours] : [ours];
    }

    function ask(app: SystemTrayItem): void {
        item = app;
        inside = [];
        open();
    }

    model: rows
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnReleaseOutsideParent // a press would lose the next clicks
    onChosen: index => {
        const row = rows[index];
        if (row.back)
            inside = inside.slice(0, -1);
        else if (row.entry?.hasChildren)
            inside = [...inside, row.entry];
        else if (row.pin)
            return pinned ? Pins.unpin(item) : void Pins.pin(item);
        else
            return row.entry.triggered();
        open();
    }

    // an entry lives only while the menu it is in stays open, so all of them do
    QsMenuOpener {
        id: opener
        menu: root.item?.menu ?? null
    }
    Variants {
        id: deeper
        model: root.inside

        QsMenuOpener {
            required property var modelData
            menu: modelData
        }
    }
}

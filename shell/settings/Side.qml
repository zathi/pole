import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// The pages, or the settings that match on any of them. Narrow, only the icons.
Item {
    id: root

    property string page
    property bool compact: false
    readonly property string query: compact ? "" : search.text.trim()
    readonly property var hits: query === "" ? [] : [].concat(...Pages.all.map(page => {
        const names = Pages.names(page).filter(n => Pages.shows(n) && Pages.matches(n, query));
        if (names.length === 0 && !Pages.has(`${page.name} ${page.text}`, query))
            return [];
        return names.length === 0 ? [{ group: page.section }, { text: page.name, icon: page.icon, page: page.name, setting: "" }]
            : [{ group: page.name }, ...names.map(n => ({ text: Pages.settings[n].title, icon: page.icon, page: page.name, setting: n }))];
    }))
    readonly property var places: [].concat(...Pages.all.map((page, i) => [
        ...(page.section === Pages.all[i - 1]?.section ? [] : [{ group: page.section }]),
        { text: page.name, icon: page.icon, page: page.name, setting: "",
            count: page.name === Profiles.active ? "on" : "" }
    ]))
    readonly property var rows: query === "" ? places : hits

    signal chosen(string page, string setting)

    function choose(row: var): void {
        search.input.clear();
        chosen(row.page, row.setting);
    }

    implicitWidth: compact ? Livery.sizeHeightDefault + 2 * Spec.sidebarPaddingX : Spec.sidebar

    Rectangle {
        anchors.fill: parent
        color: Livery.bgPanel
    }
    DragHandler {
        target: null
        onActiveChanged: if (active) QsWindow.window.startSystemMove()
    }

    SearchField {
        id: search
        x: Spec.sidebarPaddingX
        y: Spec.sidebarPaddingY
        width: parent.width - 2 * x
        slash: false
        visible: !root.compact
        Keys.onReturnPressed: {
            const first = root.hits.find(r => r.page);
            if (first)
                root.choose(first);
        }
        Keys.onDownPressed: list.forceActiveFocus(Qt.TabFocusReason)
    }
    ScrollArea {
        id: scroll
        y: Spec.sidebarPaddingY + (root.compact ? 0 : search.height + Livery.spaceControls)
        width: parent.width
        height: parent.height - y
        contentHeight: list.height + Spec.sidebarPaddingY

        // keeps the row the keys are on in sight, with one more beside it
        function follow(): void {
            if (contentHeight <= height)
                return;
            const row = list.height / root.rows.length;
            contentY = Math.max(0, Math.min(contentHeight - height,
                Math.min(Math.max(contentY, (list.index + 2) * row + row - height), (list.index - 1) * row)));
        }

        Sidebar {
            id: list
            x: Spec.sidebarPaddingX
            width: parent.width - 2 * x
            compact: root.compact
            model: root.rows
            current: root.query === "" ? root.rows.findIndex(r => r.page === root.page) : -1
            onIndexChanged: Qt.callLater(scroll.follow)
            onChosen: i => root.choose(root.rows[i])
        }
    }
    EmptyState {
        anchors.horizontalCenter: parent.horizontalCenter
        y: scroll.y + Livery.spaceControls
        text: "nothing matches"
        visible: root.query !== "" && root.hits.length === 0
    }
}

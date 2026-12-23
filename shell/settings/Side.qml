import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// The profiles and the pages, or the settings that match on any of them. Narrow,
// only icons: the search opens over the page then, and leaves again. To take the
// narrow one out, never set compact.
FocusScope {
    id: root

    property string page
    property bool compact: false
    property bool opened: false // the whole of it, over the page, while it is compact
    readonly property bool icons: compact && !opened
    readonly property string query: search.text.trim()
    readonly property var hits: query === "" ? [] : [].concat(...Pages.all.map(page => {
        const names = Pages.names(page).filter(n => Pages.shows(n) && Pages.matches(n, query));
        const rows = [...(Pages.has(page.name, query) ? [{ text: Pages.capital(page.name), page: page.name, setting: "" }] : []),
            ...names.map(n => ({ text: Pages.settings[n].title, page: page.name, setting: n })),
            ...(page.finds ?? []).filter(t => Pages.has(t, query)).map(t => ({ text: t, page: page.name, setting: "" }))];
        if (rows.length === 0 && Pages.has(page.text, query))
            return [{ group: Pages.capital(page.section) }, { text: Pages.capital(page.name), page: page.name, setting: "" }];
        return rows.length === 0 ? [] : [{ group: Pages.capital(page.name) }, ...rows];
    }))
    readonly property var places: [].concat(...Pages.all.map((page, i) => [
        ...(page.section === Pages.all[i - 1]?.section ? [] : [{ group: Pages.capital(page.section) }]),
        { text: Pages.capital(page.name), icon: page.icon, page: page.name, setting: "", profile: page.section === "profiles" }
    ]))
    readonly property var rows: query === "" ? places : hits

    signal chosen(string page, string setting)

    function choose(row: var): void {
        search.input.clear();
        opened = false;
        chosen(row.page, row.setting);
    }
    // what a profile does now, or else when it comes
    function hint(name: string): string {
        const n = Object.keys(Config.profileSet(name)).length, w = Profiles.when(name);
        if (Profiles.active === name)
            return n === 1 ? "1 change" : `${n} changes`;
        return Profiles.minutes(w.from) >= 0 && Profiles.minutes(w.to) >= 0 ? `After ${w.from}` : w.screen ? w.screen : w.network ? "Network"
            : w.power === "saver" ? "Power saver" : w.power === "battery" ? "On battery" : w.full ? "Full screen" : "";
    }

    implicitWidth: compact ? Livery.sizeHeightDefault + 2 * Spec.sidebarIconsPadding : Spec.sidebar
    onCompactChanged: opened = false
    onActiveFocusChanged: if (!activeFocus) opened = false

    Shortcut {
        sequence: "/"
        enabled: root.icons
        onActivated: root.find()
    }
    function find(): void {
        opened = true;
        search.input.forceActiveFocus(Qt.ShortcutFocusReason);
    }

    MouseArea {
        width: root.QsWindow.window?.width ?? 0
        height: parent.height
        enabled: root.opened
        visible: enabled
        onReleased: root.opened = false
    }

    Rectangle {
        id: panel
        width: root.icons ? root.width : Spec.sidebar
        height: parent.height
        color: Livery.bgPanel
        Keys.onEscapePressed: event => {
            event.accepted = root.opened;
            root.opened = false;
        }

        DragHandler {
            target: null
            onActiveChanged: if (active) QsWindow.window.startSystemMove()
        }
        Rectangle {
            anchors.right: parent.right
            width: Spec.line
            height: parent.height
            color: Livery.lineSubtle
        }

        SearchField {
            id: search
            x: Spec.sidebarPadding
            y: Spec.sidebarPadding
            width: parent.width - 2 * x
            visible: !root.icons
            Keys.onReturnPressed: {
                const first = root.hits.find(r => r.page);
                if (first)
                    root.choose(first);
            }
            Keys.onDownPressed: list.forceActiveFocus(Qt.TabFocusReason)
        }
        Button {
            x: Spec.sidebarIconsPadding
            y: Spec.sidebarPadding
            icon: "search"
            tip: "Search"
            visible: root.icons
            onClicked: root.find()
        }

        ScrollArea {
            id: scroll
            y: Spec.sidebarPadding + (root.icons ? Livery.sizeHeightDefault : search.height) + Livery.spaceIconLabel
            width: parent.width
            height: parent.height - y
            contentHeight: list.height + Spec.sidebarPadding

            Roving {
                id: list

                readonly property int current: root.query === "" ? root.rows.findIndex(r => r.page === root.page) : -1

                x: root.icons ? Spec.sidebarIconsPadding : Spec.sidebarPadding
                width: parent.width - 2 * x
                height: column.height
                count: root.rows.length
                horizontal: false
                vertical: true
                usable: i => root.rows[i]?.group === undefined
                onCurrentChanged: index = Math.max(0, current)
                onPicked: i => { if (usable(i)) root.choose(root.rows[i]); }
                onIndexChanged: Qt.callLater(() => { if (each.itemAt(index)) scroll.show(each.itemAt(index)); })

                Column {
                    id: column
                    width: parent.width
                    spacing: root.icons ? Livery.spaceChip : 0

                    Repeater {
                        id: each
                        model: root.rows

                        Item {
                            id: slot

                            required property int index
                            required property var modelData
                            readonly property bool group: modelData.group !== undefined

                            width: column.width
                            implicitHeight: !group ? place.height : root.icons ? Spec.sidebarLine : Spec.sidebarGroup
                            visible: !group || !root.icons || index > 0

                            SmallLabel {
                                x: Spec.sidebarText
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Livery.spaceChip
                                text: slot.modelData.group ?? ""
                                visible: slot.group && !root.icons
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - Livery.spaceControls
                                height: Spec.line
                                color: Livery.lineDefault
                                visible: slot.group && root.icons
                            }
                            Place {
                                id: place
                                width: parent.width
                                visible: !slot.group
                                row: slot.modelData
                                selected: slot.index === list.current
                                focusItem: list
                                focused: list.ringed && slot.index === list.index
                                onClicked: root.choose(slot.modelData)
                            }
                        }
                    }
                }
            }
        }
        EmptyState {
            anchors.horizontalCenter: parent.horizontalCenter
            y: scroll.y + Livery.spaceControls
            text: "Nothing matches"
            visible: root.query !== "" && root.hits.length === 0
        }
    }

    component Place: Control {
        id: place

        property var row
        property bool selected
        readonly property bool profile: row.profile ?? false
        readonly property bool on: profile && Profiles.active === row.page
        readonly property color ink: selected || hovered || ringed || on ? look.textPrimary : look.textSecondary

        implicitHeight: root.icons && !profile ? Livery.sizeHeightDefault : Livery.sizeHeightDense
        radius: Livery.radiusControlS
        Accessible.role: Accessible.ListItem
        Accessible.name: (profile ? "Profile, " : "") + (row.text ?? "") + (on ? ", in force" : "")
        Accessible.selected: selected

        Rectangle {
            anchors.fill: parent
            radius: place.radius
            color: place.selected && !place.held ? place.look.bgHover : place.surface("transparent")
        }
        // a profile: full while it is in force. a page: purple while it is the one open
        Rectangle {
            x: root.icons ? (parent.width - width) / 2 : Spec.sidebarText
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.sidebarPoint
            height: width
            radius: width / 2
            color: place.profile ? (place.on ? place.look.textPrimary : "transparent") : place.look.signalSelect
            border.width: place.profile && !place.on ? Spec.line : 0
            border.color: place.look.textTertiary
            visible: place.profile || place.selected && !root.icons
        }
        Point {
            x: -Spec.sidebarIconsPoint
            anchors.verticalCenter: parent.verticalCenter
            flag: place.look.signalSelect
            visible: place.selected && root.icons
        }
        Icon {
            anchors.centerIn: parent
            name: place.row.icon ?? ""
            color: place.ink
            visible: root.icons && !place.profile
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: Spec.sidebarText + Spec.sidebarPoint + Spec.sidebarText
            anchors.right: hint.left
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            color: place.ink
            text: place.row.text ?? ""
            visible: !root.icons
        }
        Label {
            id: hint
            anchors.right: parent.right
            anchors.rightMargin: Spec.sidebarText + (open.visible ? Spec.sidebarPoint + Livery.spaceIconLabel : 0)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.sidebarHint)
            elide: Text.ElideRight
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: place.look.textTertiary
            text: place.profile ? root.hint(place.row.page) : ""
            visible: !root.icons
        }
        Point {
            id: open
            anchors.right: parent.right
            anchors.rightMargin: Spec.sidebarText
            anchors.verticalCenter: parent.verticalCenter
            flag: place.look.signalSelect
            visible: place.profile && place.selected && !root.icons
        }
        Tooltip {
            text: root.icons ? place.row.text ?? "" : ""
            wanted: place.hovered || place.ringed
        }
    }
}

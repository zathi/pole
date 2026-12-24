import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.settings

// The menu: the profile in force, the search, and every page with a word on what is
// in force there. Typing puts the settings that match in the place of the pages.
// Narrow, it is only icons, and the search opens the whole of it over the page.
FocusScope {
    id: root

    property string page
    property bool compact: false
    property bool opened: false // the whole of it, over the page, while it is compact
    readonly property bool icons: compact && !opened
    readonly property string query: search.text.trim()
    readonly property var hits: query === "" ? [] : [].concat(...Pages.all.map(page => {
        const at = Pages.where(page.name), icon = Pages.under(page.name)?.icon ?? page.icon;
        const hit = (title, what, place) => ({ title, what, place, icon, page: page.name });
        const own = Pages.has(page.tab ?? page.name, query) || Pages.has(at, query);
        const rows = [...(own ? [hit(page.tab ?? Pages.capital(page.name), "", page.tab ? at : "Page")] : []),
            ...Pages.names(page).filter(n => Pages.shows(n) && Pages.matches(n, query)).map(n => hit(Pages.settings[n].title, n, at)),
            ...(page.finds ?? []).filter(t => Pages.has(t, query)).map(t => hit(t, t, at))];
        return rows.length === 0 && Pages.has(page.text, query) ? [hit(page.tab ?? Pages.capital(page.name), "", page.tab ? at : "Page")] : rows;
    })).sort((a, b) => starts(b) - starts(a)) // what starts with it comes first
    readonly property var places: Pages.menu.map(m => Object.assign({ page: m.tabs[0], what: "", title: m.name }, m))
    readonly property var rows: query === "" ? places : hits
    readonly property int current: query === "" ? places.findIndex(m => m.tabs.includes(page)) : -1
    readonly property int last: places.length - 1 // About, alone at the bottom

    signal chosen(string page, string what)

    function starts(row: var): int {
        return row.title.toLowerCase().startsWith(query.toLowerCase()) ? 1 : 0;
    }
    function choose(row: var): void {
        search.input.clear();
        opened = false;
        chosen(row.page, row.what);
    }
    function find(): void {
        opened = true;
        search.input.forceActiveFocus(Qt.ShortcutFocusReason);
    }

    implicitWidth: compact ? Spec.menuIcons : Spec.menu
    onCompactChanged: opened = false
    Component.onCompleted: NiriFile.refresh() // the layout of the keyboard is there
    onActiveFocusChanged: if (!activeFocus) opened = false

    Shortcut {
        sequence: "/"
        enabled: root.icons
        onActivated: root.find()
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
        readonly property int inset: root.icons ? Spec.menuIconsPadding : Spec.menuPadding

        width: root.icons ? Spec.menuIcons : Spec.menu
        height: parent.height
        radius: Livery.radiusCard
        color: Livery.bgGroup
        Keys.onEscapePressed: event => {
            event.accepted = root.opened;
            root.opened = false;
        }

        DragHandler {
            target: null
            onActiveChanged: if (active) QsWindow.window.startSystemMove()
        }

        ProfileMenu {
            id: profile
            x: panel.inset
            y: panel.inset
            width: parent.width - 2 * x
            compact: root.icons
            page: root.page
            onEdited: name => root.chosen(name, "")
        }

        Item {
            id: rest
            anchors.top: profile.bottom
            anchors.bottom: parent.bottom
            width: parent.width
            opacity: profile.opened ? Spec.menuBehind : 1
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }

            SearchField {
                id: search
                x: panel.inset
                y: Spec.menuSearchTop
                width: parent.width - 2 * x
                placeholder: "Search settings"
                visible: !root.icons
                onEdited: list.index = 0
                Keys.onReturnPressed: if (root.hits[list.index]) root.choose(root.hits[list.index])
                Keys.onDownPressed: root.query === "" ? list.forceActiveFocus(Qt.TabFocusReason) : list.go(list.index + 1, 1)
                Keys.onUpPressed: if (root.query !== "") list.go(list.index - 1, -1)
            }
            Button {
                x: panel.inset
                y: Livery.spaceIconLabel
                size: Livery.sizeHeightField
                iconSize: Spec.menuIcon
                icon: "search"
                tip: "Search settings"
                visible: root.icons
                onClicked: root.find()
            }

            Roving {
                id: list

                anchors.top: search.bottom
                anchors.topMargin: root.icons ? Livery.spaceIconLabel : Spec.menuSearchBottom
                anchors.bottom: parent.bottom
                anchors.bottomMargin: panel.inset
                x: panel.inset
                width: parent.width - 2 * x
                count: root.rows.length
                horizontal: false
                vertical: true
                onPicked: i => { if (root.rows[i]) root.choose(root.rows[i]); }
                onIndexChanged: Qt.callLater(() => { if (index !== root.last && each.itemAt(index)) scroll.show(each.itemAt(index)); })

                Connections {
                    target: root
                    function onCurrentChanged(): void { list.index = Math.max(0, root.current); }
                }

                ScrollArea {
                    id: scroll
                    width: parent.width
                    height: bottom.y
                    contentHeight: column.height
                    // the card of what is not saved takes room: the page on show stays in sight
                    onHeightChanged: if (root.query === "" && each.itemAt(root.current)) show(each.itemAt(root.current))

                    Column {
                        id: column
                        width: parent.width

                        SmallHead {
                            text: root.hits.length === 0 ? "Nothing matches" : root.hits.length === 1 ? "1 setting" : `${root.hits.length} settings`
                            visible: root.query !== ""
                        }
                        Repeater {
                            id: each
                            model: root.query === "" ? root.rows.slice(0, root.last) : root.rows

                            Column {
                                id: slot

                                required property int index
                                required property var modelData
                                readonly property bool heads: root.query === "" && modelData.section !== root.rows[index - 1]?.section

                                width: column.width

                                SmallHead {
                                    text: slot.modelData.section ?? ""
                                    visible: slot.heads && !root.icons
                                }
                                Item {
                                    width: parent.width
                                    height: Spec.menuLine
                                    visible: slot.heads && root.icons && slot.index > 0

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: Spec.menuIconsLine
                                        height: Spec.line
                                        color: Livery.lineDefault
                                    }
                                }
                                Place {
                                    index: slot.index
                                    row: slot.modelData
                                }
                            }
                        }
                    }
                }
                Column {
                    id: bottom
                    anchors.bottom: parent.bottom
                    width: parent.width

                    Unsaved {
                        width: parent.width
                        icons: root.icons
                    }
                    Item {
                        width: parent.width
                        height: Spec.menuLine

                        Rectangle {
                            anchors.centerIn: parent
                            width: root.icons ? Spec.menuIconsLine : parent.width - 2 * Spec.menuRow
                            height: Spec.line
                            color: Livery.lineSubtle
                        }
                    }
                    Place {
                        index: root.last
                        row: root.places[root.last]
                        visible: root.query === ""
                    }
                    Row {
                        x: Spec.menuRow
                        height: Livery.sizeHeightDefault
                        spacing: Livery.spaceIconLabel
                        visible: root.query !== ""

                        Keycap {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "↵"
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            type: Livery.typeLabelPointer
                            font.letterSpacing: 0
                            color: Livery.textSecondary
                            text: "Opens it, and points at it"
                        }
                    }
                }
            }
        }
    }

    component SmallHead: Item {
        property alias text: words.text
        width: parent?.width ?? 0
        height: Spec.menuGroup

        Label {
            id: words
            x: Spec.menuRow
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Livery.spaceChip
            type: Livery.typeLabelPointer
            font.pixelSize: Livery.typeBodyPointer.size * grow
            font.letterSpacing: 0
            color: Livery.textTertiary
        }
    }

    component Place: Control {
        id: place

        property int index
        property var row: ({})
        readonly property bool hit: root.query !== ""
        readonly property bool here: hit ? index === list.index : index === root.current
        readonly property color ink: here || hovered || ringed ? look.textPrimary : look.textSecondary

        width: parent?.width ?? 0
        implicitHeight: hit ? Spec.menuHit : Spec.menuPlace
        focusItem: list
        focused: list.ringed && index === list.index
        Accessible.role: Accessible.ListItem
        Accessible.name: [row.title, hit ? row.place : row.now?.() ?? ""].filter(t => t).join(", ")
        Accessible.selected: here
        onClicked: root.choose(row)

        Rectangle {
            anchors.fill: parent
            radius: place.radius
            color: place.here && !place.held ? place.look.bgHover : place.surface("transparent")
        }
        Icon {
            size: Spec.menuIcon
            line: Kit.Spec.glyphLineSmall
            id: icon
            x: root.icons ? (parent.width - width) / 2 : Spec.menuRow
            anchors.verticalCenter: parent.verticalCenter
            name: place.row.icon ?? ""
            color: place.here && !place.hit ? place.look.signalSelect : place.ink
        }
        Column {
            anchors.left: icon.right
            anchors.leftMargin: Spec.menuRow
            anchors.right: state.visible ? state.left : parent.right
            anchors.rightMargin: !state.visible ? Spec.menuRow : state.text === "" ? 0 : Livery.spaceIconLabel
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.icons

            Label {
                id: name
                width: parent.width
                elide: Text.ElideRight
                font.weight: place.here || place.hit ? Livery.typeTitlePointer.weight : Livery.typeBodyPointer.weight
                color: place.hit ? place.look.textPrimary : place.ink
                text: place.row.title ?? ""
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeBodyPointer
                color: place.look.textTertiary
                text: place.row.place ?? ""
                visible: text !== ""
            }
        }
        Label {
            id: state
            anchors.right: parent.right
            anchors.rightMargin: Spec.menuRow
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.menuState)
            elide: Text.ElideRight
            type: Livery.typeLabelPointer
            font.pixelSize: Livery.typeBodyPointer.size * grow
            font.letterSpacing: 0
            color: place.look.textTertiary
            text: place.row.now?.() ?? ""
            // the name comes first: with larger text there may be no room for both
            visible: !root.icons && icon.x + icon.width + Spec.menuRow + whole.advanceWidth + Livery.spaceIconLabel + width + Spec.menuRow <= place.width
        }
        // the name as wide as it gets, so that picking a page does not move anything
        TextMetrics {
            id: whole
            font.family: name.font.family
            font.pixelSize: name.font.pixelSize
            font.letterSpacing: name.font.letterSpacing
            font.weight: Livery.typeTitlePointer.weight
            text: name.text
        }
        Tooltip {
            text: root.icons ? place.row.title ?? "" : ""
            wanted: place.hovered || place.ringed
        }
    }
}

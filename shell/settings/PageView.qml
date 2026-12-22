import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// One page: its search, its name, its hero and its settings in groups.
ScrollArea {
    id: root

    required property var page
    property string found // the setting a search led to
    readonly property var names: Pages.names(page)
    readonly property var changed: names.concat(page.own ?? []).filter(n => Config.changed(n))
    readonly property string query: search.text.trim()
    property var before: null // what the reset took away, while it can come back

    function shown(name: string): bool {
        return Pages.shows(name) && (query === "" || Pages.matches(name, query));
    }
    function reveal(name: string): void {
        search.input.clear();
        found = name;
        Qt.callLater(() => {
            for (let g = 0; g < groups.count; g++)
                groups.itemAt(g).reveal(name);
        });
    }

    contentHeight: column.height + 2 * Spec.padding
    onQueryChanged: contentY = 0
    onPageChanged: {
        search.input.clear();
        found = "";
        before = null;
        contentY = 0;
    }

    Timer {
        id: undo
        interval: Livery.durationUndo
        onTriggered: root.before = null
    }

    Column {
        id: column
        x: Spec.padding
        y: Spec.padding
        width: root.width - 2 * x
        spacing: Spec.gap

        Item {
            width: parent.width
            height: search.implicitHeight

            SearchField {
                id: search
                width: parent.width - (side.width > 0 ? side.width + Livery.spaceControls : 0)
                placeholder: "search this page"
                onEdited: root.found = ""
            }
            Row {
                id: side
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                HoldButton {
                    text: root.changed.length === 1 ? "reset 1 change" : `reset ${root.changed.length} changes`
                    verb: "reset"
                    visible: root.changed.length > 0
                    onConfirmed: {
                        root.before = root.changed.reduce((all, n) => Object.assign(all, { [n]: Config.base[n] }), {});
                        undo.restart();
                        Config.reset(root.changed);
                    }
                }
                Button {
                    text: "undo reset"
                    visible: root.before !== null && root.changed.length === 0
                    onClicked: {
                        Config.put(root.before);
                        root.before = null;
                    }
                }
            }
        }

        Group {
            width: parent.width
            visible: Config.broken || Config.unsaved

            SettingRow {
                title: "settings.json cannot be read"
                text: "it has a mistake in it, so new choices last only until pole closes. fix the file, or start over with the defaults"
                error: true
                visible: Config.broken

                HoldButton {
                    text: "start over"
                    onConfirmed: Config.startOver()
                }
            }
            SettingRow {
                title: "settings.json cannot be saved"
                text: "new choices last only until pole closes"
                error: true
                visible: Config.unsaved
            }
        }

        Column {
            width: parent.width
            spacing: Spec.titleGap

            Label {
                type: Livery.typeDisplaySPointer
                text: root.page.name
            }
            Label {
                width: parent.width
                color: look.textSecondary
                wrapMode: Text.WordWrap
                text: root.page.text
            }
        }

        Loader {
            width: parent.width
            source: root.page.hero
            visible: root.query === ""
        }

        Loader {
            id: more
            width: parent.width
            source: root.page.rows ?? ""
            visible: item?.any ?? false

            Binding {
                target: more.item
                property: "query"
                value: root.query
            }
        }

        Repeater {
            id: groups
            model: root.page.groups

            Column {
                id: group

                required property var modelData

                function reveal(name: string): void {
                    for (let i = 0; i < rows.count; i++)
                        if (rows.itemAt(i).name === name)
                            root.show(rows.itemAt(i));
                }

                width: column.width
                spacing: Spec.labelGap
                visible: modelData[1].some(n => root.shown(n))

                SmallLabel {
                    text: group.modelData[0]
                    visible: text !== ""
                }
                Group {
                    width: parent.width

                    Repeater {
                        id: rows
                        model: group.modelData[1]
                        visible: false // the group counts its visible rows

                        Setting {
                            required property string modelData
                            name: modelData
                            visible: root.shown(name)
                            selected: root.found === name
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: Spec.empty
            visible: root.query !== "" && !root.names.some(n => root.shown(n)) && !more.visible

            EmptyState {
                anchors.centerIn: parent
                text: "nothing on this page matches"
            }
        }
    }
}

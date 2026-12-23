import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// One page: its banner, what you changed on it, and its settings in groups.
Item {
    id: root

    required property var page
    property bool tight: false
    property real covered: 0 // at the bottom, by the save bar
    // The banner gets smaller as the page scrolls and stays at the top. False: it
    // scrolls away with the rest.
    readonly property bool stays: true
    property string found // the setting a search led to
    readonly property var names: Pages.names(page)
    readonly property var changed: [...new Set(names.concat(page.own ?? []))].filter(n => Draft.changed(n))
    readonly property var ours: names.filter(n => Draft.profileSet(Config.profile)[n] !== undefined) // the profile in force has its own
    property var before: null // what the reset took away, while it can come back

    function reveal(name: string): void {
        found = name;
        Qt.callLater(() => {
            for (let g = 0; g < groups.count; g++)
                groups.itemAt(g).reveal(name);
        });
    }
    // under the banner, small by then
    function show(item: Item): void {
        const y = item.mapToItem(scroll.contentItem, 0, 0).y;
        const top = Spec.pageTop + (stays ? Spec.heroSmall : 0) + Spec.sectionGap;
        if (y + item.height > scroll.contentY + scroll.height - Spec.pageBottom - root.covered || y < scroll.contentY + top)
            scroll.contentY = Math.max(0, Math.min(scroll.contentHeight - scroll.height, y - top - Spec.sectionGap));
    }

    onPageChanged: {
        found = "";
        before = null;
        scroll.contentY = 0;
    }

    Timer {
        id: undo
        interval: Livery.durationUndo
        onTriggered: root.before = null
    }

    ScrollArea {
        id: scroll
        anchors.fill: parent
        contentHeight: column.y + column.height + Spec.pageBottom + root.covered

        Item {
            z: 1
            y: root.stays ? scroll.contentY : 0
            width: parent.width
            height: Spec.pageTop + banner.height

            Rectangle {
                width: parent.width
                height: parent.height + Spec.heroUnder
                color: Livery.bgPanel
                visible: root.stays && scroll.contentY > 0
            }
            Loader {
                id: banner
                x: column.x
                y: Spec.pageTop
                width: column.width
                source: Pages.hero
                onLoaded: arrive.restart()

                NumberAnimation {
                    id: arrive
                    target: banner
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Motion.fade
                }

                Binding {
                    target: banner.item
                    property: "shrink"
                    value: root.stays ? Math.max(0, Math.min(1, scroll.contentY / (Spec.hero - Spec.heroSmall))) : 0
                }
            }
        }

        Column {
            id: column
            x: root.tight ? Spec.pageTop : Spec.padding
            y: Spec.pageTop + Spec.hero + Spec.sectionGap
            width: root.width - 2 * x
            spacing: Spec.sectionGap

            // always there on a page with settings, so that a first change moves nothing
            Item {
                width: parent.width
                height: Livery.sizeHeightDefault
                visible: root.names.length + (root.page.own ?? []).length > 0

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Livery.spaceIconLabel

                    Point {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.changed.length + root.ours.length > 0
                    }
                    Label {
                        color: root.changed.length + root.ours.length > 0 ? look.textBody : look.textTertiary
                        text: [root.changed.length > 0 ? `${root.changed.length} changed` : "",
                            root.ours.length > 0 ? `${root.ours.length} changed in ${Pages.capital(Config.profile)}` : ""].filter(t => t !== "").join(" · ") || "Nothing changed here"
                    }
                }
                Row {
                    anchors.right: parent.right

                    HoldButton {
                        text: root.changed.length === 1 ? "Reset 1 change" : `Reset ${root.changed.length} changes`
                        verb: "Reset"
                        visible: root.changed.length > 0
                        onConfirmed: {
                            root.before = root.changed.reduce((all, n) => Object.assign(all, { [n]: Draft.base[n] }), {});
                            undo.restart();
                            Draft.reset(root.changed);
                        }
                    }
                    Button {
                        text: "Undo reset"
                        visible: root.before !== null && root.changed.length === 0
                        onClicked: {
                            Draft.put(root.before);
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
                    text: "It has a mistake in it, so new choices last only until Pole closes. Fix the file, or start over with the defaults"
                    error: true
                    visible: Config.broken

                    HoldButton {
                        text: "Start over"
                        onConfirmed: Config.startOver()
                    }
                }
                SettingRow {
                    title: "settings.json cannot be saved"
                    text: "New choices last only until Pole closes"
                    error: true
                    visible: Config.unsaved
                }
            }

            Loader {
                width: parent.width
                source: root.page.rows ?? ""
                visible: status === Loader.Ready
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
                    visible: modelData[1].some(n => Pages.shows(n))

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
                                visible: Pages.shows(name)
                                selected: root.found === name
                            }
                        }
                    }
                }
            }

            // and what is drawn its own way after them
            Loader {
                width: parent.width
                source: root.page.more ?? ""
                visible: status === Loader.Ready
            }
        }
    }
}

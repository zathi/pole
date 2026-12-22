import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.dialogs

// What the island shows while an app wants to share the screen: what it may see,
// and nothing chosen for good. It starts on cancel.
FocusScope {
    id: root

    required property var share

    property bool windowed: false
    property string screen // the picked one, by name
    property int win: -1

    readonly property var screens: Quickshell.screens
    // one screen after the other, each by workspace, in niri's order
    readonly property var windows: {
        const places = {};
        [...Niri.workspaces].sort((a, b) => (a.output ?? "").localeCompare(b.output ?? "") || a.idx - b.idx)
            .forEach((w, i) => places[w.id] = i);
        return Object.values(Niri.windows).sort((a, b) =>
            (places[a.workspace_id] ?? 0) - (places[b.workspace_id] ?? 0)
            || (a.layout.pos_in_scrolling_layout?.[0] ?? Infinity) - (b.layout.pos_in_scrolling_layout?.[0] ?? Infinity)
            || a.id - b.id);
    }
    readonly property var picked: windowed ? Niri.windows[win] ?? null : screens.find(s => s.name === screen) ?? null
    readonly property string target: !picked ? "" : windowed ? nameOf(picked) : screen

    function entryOf(window: var): var {
        return root.share.listed ? DesktopEntries.heuristicLookup(window.app_id ?? "") : null;
    }
    function nameOf(window: var): string {
        return entryOf(window)?.name || window.app_id || "window";
    }
    function start(): void {
        windowed = !share.screens;
        screen = Shared.output || (screens[0]?.name ?? "");
        const front = Niri.workspaces.find(w => w.is_focused)?.active_window_id;
        win = Niri.windows[front] ? front : windows[0]?.id ?? -1;
        list.contentY = 0;
        no.forceActiveFocus();
    }
    function answer(): void {
        if (picked)
            share.answer(windowed ? `window ${win}` : `screen ${screen}`);
    }

    focus: true
    implicitHeight: column.implicitHeight + 2 * Spec.padding
    Component.onCompleted: Qt.callLater(start)

    Connections {
        target: root.share
        function onTurnChanged(): void { root.start(); }
    }

    Column {
        id: column
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * Spec.padding
        spacing: Spec.gap

        Head {
            width: parent.width
            icon: "display"
            picture: root.share.entry?.icon ?? ""
            title: `${root.share.name} wants to share your screen`
            text: "pick what it can see, it sees nothing else"
        }
        Tabs {
            model: ["screens", "windows"]
            current: root.windowed ? 1 : 0
            visible: root.share.screens && root.share.windows
            onChosen: i => {
                root.windowed = i === 1;
                list.contentY = 0;
            }
        }
        ScrollArea {
            id: list

            // room for the ring around a picture
            readonly property real edge: Kit.Spec.focusGap + Kit.Spec.focusLine

            x: -edge
            width: parent.width + 2 * edge
            height: Math.min(contentHeight, Spec.shareTall)
            contentHeight: (grid.count > 0 ? grid.height : nothing.height + 2 * Livery.spaceSection) + 2 * edge

            EmptyState {
                id: nothing
                anchors.horizontalCenter: parent.horizontalCenter
                y: Livery.spaceSection
                text: "no windows open"
                visible: grid.count === 0
            }
            Roving {
                id: grid

                readonly property int across: root.windowed ? Spec.windows : Spec.screens

                x: list.edge
                y: list.edge
                width: list.width - 2 * list.edge
                height: pictures.height
                count: root.windowed ? root.windows.length : root.screens.length
                readonly property int current: Math.max(0, root.windowed ? root.windows.findIndex(w => w.id === root.win)
                    : root.screens.findIndex(s => s.name === root.screen))
                onCurrentChanged: index = current
                wraps: false
                activeFocusOnTab: count > 0
                // up and down are a row away
                claim: key => {
                    const by = key === Qt.Key_Up ? -across : key === Qt.Key_Down ? across : 0;
                    if (by !== 0 && index + by >= 0 && index + by < count)
                        pick(index + by);
                    return by !== 0;
                }
                onMoved: i => pick(i)
                onPicked: yes.forceActiveFocus(Qt.TabFocusReason)

                function pick(i: int): void {
                    if (root.windowed)
                        root.win = root.windows[i].id;
                    else
                        root.screen = root.screens[i].name;
                    list.show(pictures.itemAt(i));
                }

                Grid {
                    id: pictures

                    function itemAt(i: int): Item {
                        return cells.itemAt(i);
                    }

                    columns: grid.across
                    spacing: Spec.pictureGap

                    Repeater {
                        id: cells
                        model: ScriptModel {
                            values: root.windowed ? root.windows.map(w => `window ${w.id}`) : root.screens.map(s => `screen ${s.name}`)
                        }

                        Picture {
                            id: cell

                            required property int index
                            required property string modelData
                            readonly property string kind: modelData.split(" ")[0]
                            readonly property string of: modelData.slice(kind.length + 1)
                            readonly property var window: kind === "window" ? Niri.windows[of] ?? null : null
                            readonly property var place: window ? Niri.workspaces.find(w => w.id === window.workspace_id) : null
                            readonly property var monitor: kind === "screen" ? root.screens.find(s => s.name === of) ?? null : null
                            readonly property int holds: monitor ? Object.values(Niri.windows).filter(w =>
                                Niri.workspaces.find(p => p.id === w.workspace_id)?.output === of).length : 0

                            width: (grid.width - (grid.across - 1) * Spec.pictureGap) / grid.across
                            tall: window ? Spec.windowHeight : Spec.screenHeight
                            target: modelData
                            // only what is in sight is streamed
                            live: y + height > list.contentY && y < list.contentY + list.height
                            icon: window ? root.entryOf(window)?.icon ?? "" : ""
                            glyph: window ? "window" : "display"
                            title: window ? window.title || root.nameOf(window) : of
                            detail: monitor ? `${Math.round(monitor.width * monitor.devicePixelRatio)} × ${Math.round(monitor.height * monitor.devicePixelRatio)} · ${holds} ${holds === 1 ? "window" : "windows"}`
                                : place ? `workspace ${place.name || place.idx}` : ""
                            focusItem: grid
                            focused: false // its own ring is around the picture alone
                            ringedInside: grid.ringed && index === grid.index
                            selected: root.windowed ? window?.id === root.win : of === root.screen
                            onClicked: grid.pick(index)
                        }
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right
            spacing: Kit.Spec.fieldGap

            Button {
                id: no
                focus: true
                text: "cancel"
                key: "esc"
                KeyNavigation.right: yes
                onClicked: root.share.answer("")
            }
            Button {
                id: yes
                kind: "primary"
                text: root.target === "" ? "share" : `share ${root.target}`
                key: activeFocus ? "↵" : ""
                enabled: root.picked !== null
                KeyNavigation.left: no
                onClicked: root.answer()
            }
        }
    }
}

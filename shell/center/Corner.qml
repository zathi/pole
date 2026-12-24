import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.kit as Kit
import qs.island as Island
import qs.pills as Pills
import qs.services
import qs.center

// With the island off, what it would say: cards in the bottom right corner, the newest at
// the bottom, that leave by themselves. Which ones is Moments.qml's to say. Volume and
// brightness come under them. The pointer on one stops the clock of all.
Scope {
    id: root

    // over a game only what cannot wait, and what you just did
    function waits(moment: var): bool {
        return moment.kind !== "level" && !Island.Notes.critical(moment)
            && Island.Options.game(Niri.focusedWindow?.app_id ?? "") && Pills.Fullscreen.on(moment.output);
    }
    readonly property var all: Island.Options.corner ? Island.Moments.shown : []
    readonly property var now: all.filter(m => !waits(m))
    readonly property var waiting: all.filter(m => waits(m))
    readonly property var level: now.find(m => m.kind === "level") ?? null
    // it stays in the list, and does not hold back what comes after it
    onWaitingChanged: if (waiting.length > 0) Qt.callLater(skip)
    function skip(): void {
        waiting.forEach(m => Island.Moments.end(m.key));
    }

    // { key, output }, the oldest first. One stays here until it has left the screen
    property var cards: []
    property string levelOn // the screen of the last volume or brightness
    onNowChanged: {
        const fresh = now.filter(m => m.kind !== "level" && !cards.some(c => c.key === m.key));
        if (fresh.length > 0)
            cards = [...cards, ...fresh.map(m => ({ key: m.key, output: m.output }))];
        levelOn = now.find(m => m.kind === "level")?.output ?? levelOn; // "level" is told after this
    }
    function left(key: string): void {
        if (!now.some(m => m.key === key))
            cards = cards.filter(c => c.key !== key);
    }

    property int over: 0 // cards under the pointer
    readonly property bool pinning: over > 0
    onPinningChanged: Island.Moments.pinned = pinning

    // what came in while you looked at the panel, or at the list, you have seen
    property string opened
    Connections {
        target: Shared
        function onOpenChanged(): void {
            const seen = ["mod", "notifications"];
            if (Island.Options.corner && (seen.includes(Shared.open) || seen.includes(root.opened)))
                for (const m of Island.Moments.list.filter(m => m.kind === "notification"))
                    Island.Moments.end(m.key);
            root.opened = Shared.open;
        }
    }

    Variants {
        model: Quickshell.screens

        LazyLoader {
            id: loader

            required property var modelData
            readonly property var mine: root.cards.filter(c => c.output === modelData.name)
            property bool levels: false // it is there, or still leaving
            readonly property bool leveled: root.level !== null && root.levelOn === modelData.name
            onLeveledChanged: if (leveled) levels = true

            active: mine.length > 0 || levels

            PanelWindow {
                id: window

                readonly property real k: Math.min(screen.width, screen.height) / Spec.design

                screen: loader.modelData
                // as tall as the screen, so that it never changes size while a card moves
                anchors { top: true; bottom: true; right: true }
                // over what keeps space at the bottom, as the shelf
                exclusionMode: ExclusionMode.Normal
                exclusiveZone: 0
                implicitWidth: Math.ceil((Spec.cardWidth + Spec.cornerEdge + Spec.cornerShadow) * k)
                color: "transparent"
                WlrLayershell.namespace: "pole-corner"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region { item: reach }

                Item {
                    id: desk
                    width: parent.width / window.k
                    height: parent.height / window.k
                    scale: window.k
                    transformOrigin: Item.TopLeft

                    readonly property real edge: width - Spec.cornerEdge
                    readonly property real floor: height - Spec.cornerEdge
                    // the cards make room for the volume, and take it back
                    property real lift: loader.leveled ? Spec.cardHeight + Spec.gap : 0
                    Behavior on lift {
                        SequentialAnimation {
                            PauseAnimation { duration: loader.leveled ? 0 : Motion.ms(Kit.Spec.edgeWait) }
                            Morph {}
                        }
                    }

                    Item { // where the pointer finds them
                        id: reach
                        readonly property var there: Array.from({ length: cards.count }, (n, i) => cards.itemAt(i)).filter(c => c?.stands)
                        readonly property real highest: Math.min(loader.leveled ? low.y : desk.floor, ...there.map(c => c.y))
                        x: desk.edge - (there.length > 0 ? Spec.cardWidth : Spec.levelCardWidth)
                        y: highest
                        width: desk.edge - x
                        height: desk.floor - y
                    }

                    Repeater {
                        id: cards
                        model: ScriptModel { values: loader.mine.map(c => c.key) }

                        CornerCard {
                            id: card

                            required property string modelData
                            required property int index

                            moment: root.now.find(m => m.key === modelData) ?? null
                            paused: root.pinning
                            // over the ones that came after it
                            rise: {
                                let sum = 0;
                                for (let i = index + 1; i < cards.count; i++) {
                                    const under = cards.itemAt(i);
                                    if (under?.stands)
                                        sum += under.height + Spec.gap;
                                }
                                return sum;
                            }
                            anchors.right: parent.right
                            anchors.rightMargin: Spec.cornerEdge
                            y: desk.floor - desk.lift - height - risen
                            onHoverChanged: root.over += hover ? 1 : -1
                            Component.onDestruction: if (hover) root.over--
                            onGone: root.left(modelData)
                        }
                    }

                    EdgeCard {
                        id: low

                        property string what: "volume"
                        property bool hover: false

                        full: Spec.levelCardWidth
                        height: Spec.cardHeight
                        anchors.right: parent.right
                        anchors.rightMargin: Spec.cornerEdge
                        y: desk.floor - height
                        elevation: Spec.elevation(Livery.theme === "light")

                        readonly property bool here: loader.leveled
                        onHereChanged: here ? open() : close()
                        Component.onCompleted: if (here) open()
                        onClosed: if (!here) loader.levels = false
                        onHoverChanged: root.over += hover ? 1 : -1
                        Component.onDestruction: if (hover) root.over--

                        Binding on what { value: root.level?.what; when: root.level !== null; restoreMode: Binding.RestoreNone }
                        HoverHandler { onHoveredChanged: low.hover = hovered }
                        LevelCard {
                            anchors.fill: parent
                            what: low.what
                        }
                    }
                }
            }
        }
    }
    Life {
        moment: root.level
        paused: root.pinning
    }
}

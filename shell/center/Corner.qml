import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs
import qs.kit
import qs.island as Island
import qs.pills as Pills
import qs.services
import qs.center

// With the island off, what it would say: one card at a time in the bottom right corner,
// that leaves by itself. Which one, and for how long, is Moments.qml's, as on the island.
// The pointer on it stops its clock.
Scope {
    id: root

    readonly property var now: Island.Options.corner ? Island.Moments.current : null
    // over a game only what cannot wait, and what you just did
    readonly property bool playing: Island.Options.game(Niri.focusedWindow?.app_id ?? "") && Pills.Fullscreen.on(now?.output ?? "")
    readonly property bool waits: playing && now !== null && now.kind !== "level" && !Island.Notes.critical(now)
    readonly property var moment: waits ? null : now
    // it stays in the list, and does not hold back what comes after it
    onWaitsChanged: if (waits) Qt.callLater(skip)
    onNowChanged: if (waits) Qt.callLater(skip)
    function skip(): void {
        if (waits)
            Island.Moments.end(now.key);
    }
    property var kept // the card stays while it leaves
    property int came: 0 // cards that came in
    property bool over: false // the pointer is on it
    readonly property bool pinning: over && moment !== null

    onPinningChanged: Island.Moments.pinned = pinning
    onMomentChanged: {
        if (!moment) {
            leaving.restart();
            return;
        }
        const same = !leaving.running && kept?.key === moment.key;
        leaving.stop();
        kept = moment;
        if (!same)
            came++;
    }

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
    Timer {
        id: leaving
        interval: Motion.delay
    }

    LazyLoader {
        active: root.moment !== null || leaving.running

        PanelWindow {
            id: window

            readonly property real k: screen ? Math.min(screen.width, screen.height) / Spec.design : 1
            readonly property string kind: root.kept?.kind ?? ""

            screen: Quickshell.screens.find(s => s.name === root.kept?.output) ?? Quickshell.screens[0]
            anchors { bottom: true; right: true }
            // over what keeps space at the bottom, as the shelf
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: 0
            implicitWidth: Math.ceil((Spec.cardWidth + Spec.cornerEdge + Spec.cornerShadow) * k)
            implicitHeight: Math.ceil((card.height + Spec.cornerEdge + Spec.cornerShadow) * k)
            color: "transparent"
            WlrLayershell.namespace: "pole-corner"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region { item: root.moment ? card : null }

            Item {
                id: card

                property real grown: 0

                readonly property bool level: window.kind === "level"
                readonly property real needs: level ? 0 : note.visible ? note.needs : said.needs

                width: level ? Spec.levelCardWidth : Spec.cardWidth
                height: Math.max(Spec.cardHeight, Math.ceil(needs) + 2 * Spec.cardLeft)
                x: parent.width - (width + Spec.cornerEdge - Spec.cornerSlide * (1 - grown)) * window.k
                y: parent.height - (height + Spec.cornerEdge) * window.k
                scale: window.k
                transformOrigin: Item.TopLeft
                // a notification its app took back has nothing left to show
                opacity: window.kind === "notification" && !root.kept.what ? 0 : root.moment ? grown : 0
                Behavior on opacity {
                    enabled: root.moment === null
                    NumberAnimation { duration: Motion.delay }
                }

                Connections {
                    target: root
                    function onCameChanged(): void { coming.restart(); }
                }
                Component.onCompleted: coming.restart()
                Component.onDestruction: root.over = false
                Morph {
                    id: coming
                    target: card
                    property: "grown"
                    from: 0
                    to: 1
                }

                HoverHandler { onHoveredChanged: root.over = hovered }
                Elevation {
                    anchors.fill: parent
                    elevation: Spec.elevation(Livery.theme === "light")
                    radius: Livery.radiusCard
                }
                Rectangle {
                    anchors.fill: parent
                    radius: Livery.radiusCard
                    color: Livery.bgGroup
                }
                LevelCard {
                    anchors.fill: parent
                    what: visible ? root.kept.what : "volume"
                    visible: card.level
                }
                NoteRow {
                    id: note
                    card: true
                    anchors.fill: parent
                    anchors.leftMargin: Spec.cardLeft
                    anchors.rightMargin: Spec.cardRight
                    note: visible ? root.kept.what : null
                    alarm: root.kept?.what?.urgency === NotificationUrgency.Critical
                    visible: window.kind === "notification"
                    onDismissed: Island.Moments.end(root.kept.key)
                    onUsed: Island.Moments.end(root.kept.key)
                }
                Said {
                    id: said
                    anchors.fill: parent
                    anchors.leftMargin: Spec.cardLeft
                    anchors.rightMargin: Spec.cardRight
                    moment: visible ? root.kept : null
                    visible: !["", "level", "notification"].includes(window.kind)
                    onUsed: Island.Moments.end(root.kept.key)
                }
            }
        }
    }
}

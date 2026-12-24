import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// Now playing: the track and its controls, along the bottom of its cover. The cover is the
// island's own ground, so it is drawn with the shape (Body).
Item {
    id: root

    property var colours: Livery // Dark on a cover
    readonly property var player: Players.current
    signal go(string page)

    function clock(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds)), h = Math.floor(s / 3600);
        return (h ? h + ":" + Dates.two(Math.floor(s / 60) % 60) : Math.floor(s / 60)) + ":" + Dates.two(s % 60);
    }
    function key(event: var): bool {
        const act = {
            [Qt.Key_Space]: () => Players.toggle(),
            [Qt.Key_Left]: () => Players.previous(),
            [Qt.Key_Right]: () => Players.next()
        }[event.key];
        if (!act || !Players.available)
            return false;
        act();
        return true;
    }

    EmptyState {
        anchors.centerIn: parent
        text: "Nothing playing"
        action: Listening.any ? "Week" : ""
        onActed: root.go("music/week")
        visible: !Players.available
    }

    // a stream has no length, so it has no bar
    Item {
        id: along
        anchors.bottom: parent.bottom
        width: parent.width
        height: visible ? passed.height : 0
        visible: Players.available && Players.length > 0

        component Time: Mono {
            font.pixelSize: Math.max(Livery.typeBodyPointer.size, Spec.typeMin / k)
            color: root.colours.textBody
        }

        Time {
            id: passed
            text: root.clock(Players.position)
        }
        Sectors {
            x: passed.width + Livery.spaceControls
            width: parent.width - passed.width - whole.width - 2 * Livery.spaceControls
            anchors.verticalCenter: parent.verticalCenter
            lit: root.colours.textPrimary
            unlit: root.colours === Dark ? Qt.alpha(Dark.textPrimary, Spec.playGround) : Livery.lineDefault
            value: Players.length > 0 ? Players.position / Players.length : 0
        }
        Time {
            id: whole
            anchors.right: parent.right
            text: root.clock(Players.length)
        }
    }
    Column {
        anchors.bottom: controls.bottom
        width: controls.x - Spec.coverGap
        visible: Players.available

        Words {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeDisplaySPointer
            color: root.colours.textPrimary
            text: Players.title || Players.source
        }
        Words {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeBodyTouch
            color: root.colours.textBody
            text: [Players.artist, Players.album].filter(t => t).join(" · ") || (Players.title ? Players.source : "")
            visible: text !== ""
        }
    }
    Row {
        id: controls
        anchors.right: parent.right
        anchors.bottom: along.top
        anchors.bottomMargin: along.visible ? Spec.alongGap : 0
        spacing: Livery.spaceIconLabel
        visible: Players.available

        component Key: Transport {
            anchors.verticalCenter: parent.verticalCenter
            radius: side / 2
            colours: root.colours
            over: Qt.alpha(root.colours.textPrimary, Spec.playGround)
        }

        Key {
            glyph: "shuffle"
            name: "Shuffle"
            enabled: (root.player?.shuffleSupported && root.player?.canControl) ?? false
            lit: root.player?.shuffle ?? false
            dot: enabled && lit
            onClicked: root.player.shuffle = !root.player.shuffle
        }
        Key {
            glyph: "skipPrevious"
            name: "Previous"
            enabled: root.player?.canGoPrevious ?? false
            onClicked: Players.previous()
        }
        Key {
            glyph: Players.playing ? "pause" : "play"
            name: Players.playing ? "Pause" : "Play"
            side: Spec.play
            ground: Qt.alpha(root.colours.textPrimary, Spec.playGround)
            over: Qt.alpha(root.colours.textPrimary, 2 * Spec.playGround)
            enabled: root.player?.canTogglePlaying ?? false
            onClicked: Players.toggle()
        }
        Key {
            glyph: "skipNext"
            name: "Next"
            enabled: root.player?.canGoNext ?? false
            onClicked: Players.next()
        }
    }
}

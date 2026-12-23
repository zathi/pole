import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// Now playing: the track and its controls.
Item {
    id: root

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

    Item {
        anchors.fill: parent
        visible: Players.available

        Cover {
            id: cover
            source: Players.cover
        }
        Item {
            id: side
            x: cover.there ? cover.width + Spec.coverGap : 0
            width: parent.width - x
            height: Spec.cover

            Column {
                width: parent.width
                spacing: Livery.spaceChip

                Words {
                    width: parent.width
                    elide: Text.ElideRight
                    type: Livery.typeSectionTouch // Geist 500 22
                    text: Players.title
                }
                Words {
                    width: parent.width
                    elide: Text.ElideRight
                    color: Livery.textSecondary
                    text: [Players.artist, Players.album].filter(t => t).join(" — ")
                }
            }
            // a stream has no length, so it has no bar
            Item {
                anchors.bottom: parent.bottom
                width: parent.width
                height: passed.height
                visible: Players.length > 0

                Mono {
                    id: passed
                    text: root.clock(Players.position)
                }
                Sectors {
                    x: passed.width + Livery.spaceControls
                    width: parent.width - passed.width - whole.width - 2 * Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    value: Players.length > 0 ? Players.position / Players.length : 0
                }
                Mono {
                    id: whole
                    anchors.right: parent.right
                    text: root.clock(Players.length)
                }
            }
        }

        Row {
            y: Spec.controlsTop
            spacing: Livery.spaceIconLabel

            Transport {
                glyph: "shuffle"
                name: "Shuffle"
                enabled: (root.player?.shuffleSupported && root.player?.canControl) ?? false
                lit: root.player?.shuffle ?? false
                onClicked: root.player.shuffle = !root.player.shuffle
            }
            Transport {
                glyph: "skipPrevious"
                name: "Previous"
                enabled: root.player?.canGoPrevious ?? false
                onClicked: Players.previous()
            }
            Transport {
                glyph: Players.playing ? "pause" : "play"
                name: glyph
                primary: true
                enabled: root.player?.canTogglePlaying ?? false
                onClicked: Players.toggle()
            }
            Transport {
                glyph: "skipNext"
                name: "Next"
                enabled: root.player?.canGoNext ?? false
                onClicked: Players.next()
            }
        }
        Row {
            anchors.right: parent.right
            y: Spec.controlsTop + (Spec.transport - Livery.sizeHeightDefault) / 2
            spacing: Livery.spaceIconLabel

            Button {
                text: "Lyrics"
                visible: Lyrics.available
                onClicked: root.go("music/lyrics")
            }
            Button {
                text: "Week"
                onClicked: root.go("music/week")
            }
        }
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config

// What is playing. One player is current: the one that started last, and once it
// is gone, another with something on. An open browser with no track is not one.
Singleton {
    id: root

    readonly property bool available: current !== null
    readonly property string why: available ? "" : "No app is playing"

    // playerctld only repeats another player
    readonly property list<MprisPlayer> players:
        Mpris.players.values.filter(p => !p.dbusName.endsWith(".playerctld") && (p.isPlaying || p.trackTitle !== "")
            && !Config.now.ignoredPlayers.includes(p.identity))
    property MprisPlayer last: null
    readonly property MprisPlayer current: players.includes(last) ? last
        : players.find(p => p.isPlaying) ?? players[0] ?? null

    readonly property bool playing: current?.isPlaying ?? false
    readonly property bool hidden: Privacy.hides("music")
    readonly property string title: hidden && current ? "Music" : current?.trackTitle ?? ""
    readonly property string artist: hidden ? "" : current?.trackArtist ?? ""
    readonly property string album: hidden ? "" : current?.trackAlbum ?? ""
    readonly property string cover: hidden ? "" : current?.trackArtUrl ?? ""
    readonly property string source: current?.identity ?? ""
    readonly property real length: current?.lengthSupported ? current.length : 0 // seconds
    readonly property real position: current?.positionSupported ? current.position : 0

    function toggle(): void {
        if (current?.canTogglePlaying)
            current.togglePlaying();
    }
    function next(): void {
        if (current?.canGoNext)
            current.next();
    }
    function previous(): void {
        if (current?.canGoPrevious)
            current.previous();
    }
    function seek(to: real): void {
        if (current?.canSeek && current.positionSupported)
            current.position = to;
    }

    Instantiator {
        model: Mpris.players

        Connections {
            required property MprisPlayer modelData
            target: modelData
            function onPlaybackStateChanged(): void {
                if (modelData.isPlaying && !modelData.dbusName.endsWith(".playerctld"))
                    root.last = modelData;
            }
        }
    }

    // a player says where it is only when it jumps, so ask while it plays
    Timer {
        interval: Steps.clock
        running: root.playing
        repeat: true
        onTriggered: root.current.positionChanged()
    }
}

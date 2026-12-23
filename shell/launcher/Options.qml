pragma Singleton

import QtCore
import Quickshell
import qs.config

// What the person can choose about the launcher. The defaults of what Settings
// changes are in Config.
Singleton {
    readonly property bool island: Config.now.island
    readonly property bool tiles: Config.now.launcherLook === "tiles" // or in one piece
    readonly property string panel: Config.now.panelLayout // the tiles take its place
    // desktop ids, the first five are shown; empty means browser, terminal and files
    property list<string> pinned: []
    // where "search the web" goes; the words are added at the end
    readonly property string web: Config.now.webSearch
    readonly property list<string> out: Config.now.searchOff // what the search leaves out
    readonly property bool byName: Config.now.appsOrder === "name"
    readonly property list<string> hidden: Config.now.hiddenApps
    readonly property bool pastes: Config.now.clipboardEnter === "paste"
    readonly property int copies: Config.now.copiesKept // besides the pinned
    readonly property real copiesFor: Math.max(0, Config.now.copiesFor) * 3600000 // 0 is until you log out
    readonly property bool copiesLast: Config.now.copiesFor < 0 // until you clear them

    readonly property string usualPictures: place(StandardPaths.PicturesLocation) + "/Screenshots" // where niri puts its own
    readonly property string usualVideos: place(StandardPaths.MoviesLocation) + "/Recordings"
    readonly property string pictures: Config.now.shotFolder || usualPictures
    readonly property string format: Config.now.shotFormat
    readonly property bool copiesToo: Config.now.shotCopies
    readonly property bool pointer: Config.now.shotPointer
    readonly property string videos: Config.now.recordFolder || usualVideos
    readonly property int fps: Config.now.recordFps
    readonly property string quality: Config.now.recordQuality
    readonly property bool sound: Config.now.recordSound
    readonly property bool microphone: Config.now.recordMic
    readonly property bool filmsPointer: Config.now.recordPointer

    function place(which: int): string {
        return StandardPaths.writableLocation(which).toString().replace("file://", "");
    }
}

import QtQuick
import Quickshell

// What is drawn of something that is listed. Each one keeps its item by its key for as
// long as it is listed, so it can glide to its new place, and until it has faded once
// it is not. Every one of the items is a Listed.
QtObject {
    id: root

    required property var plan // by key: { x, y, width, height } and what the item shows
    property bool awake: true // it shows, or is about to
    property bool settled: false // before this, what changes is simply there
    property var keys: []
    property var gone: []
    readonly property ScriptModel model: ScriptModel { values: root.keys }

    function sync(): void {
        const listed = Object.keys(plan), had = new Set(keys);
        keys = settled ? [...keys, ...listed.filter(key => !had.has(key))] : listed;
    }
    // it has faded; many do at once
    function drop(key: string): void {
        gone.push(key);
        Qt.callLater(clear);
    }
    function clear(): void {
        const out = new Set(gone.filter(key => !(key in plan)));
        gone = [];
        keys = keys.filter(key => !out.has(key));
    }

    onPlanChanged: sync()
    // once whoever made this has filled in what was typed last time
    function settle(): void {
        settled = awake;
    }
    onAwakeChanged: {
        settled = false;
        sync();
        Qt.callLater(settle);
    }
    Component.onCompleted: {
        sync();
        Qt.callLater(settle);
    }
}

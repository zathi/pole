import QtQuick
import QtMultimedia
import Quickshell

// The sounds of one style, loaded once and ready. Only Chimes makes one: Qt Multimedia is
// named here and nowhere else, so where it is missing Pole is silent and still starts.
Scope {
    id: root

    property string style: "" // a folder in shell/sounds; none until Chimes says which

    // How many of each may sound at once. Those with more than one follow each other
    // closely, and one never cuts the tail of the last
    readonly property var voices: ({ lamp: 2, step: 4 })
    readonly property list<string> free: ["lamp", "step", "max"] // they cut nothing
    readonly property list<string> names: style === "" ? [] : ["arrive", "critical", "finished", "lamp", "unlocked", "device", "step", "max", "shot", "panel"]
        .filter(name => style !== "livery" || name !== "unlocked") // its five lamps are all there is

    function each(): var {
        const all = [];
        for (let i = 0; i < effects.count; i++)
            all.push(effects.objectAt(i));
        return all;
    }
    function sounds(name: string): bool {
        return each().some(e => e.name === name && e.playing);
    }
    function stop(): void {
        each().filter(e => e.playing).forEach(e => e.stop());
    }
    function play(name: string, volume: real): void {
        const mine = each().filter(e => e.name === name);
        if (mine.length === 0)
            return;
        if (name === "critical")
            stop();
        else if (!free.includes(name))
            each().filter(e => e.playing && !free.includes(e.name)).forEach(e => e.stop());
        const next = mine.find(e => !e.playing) ?? mine.reduce((a, b) => a.turn < b.turn ? a : b);
        next.turn = ++effects.turns;
        next.volume = volume;
        next.play();
    }

    Instantiator {
        id: effects

        property int turns: 0

        model: [...root.names, ...[...root.names].filter(n => root.voices[n]).map(n => Array(root.voices[n] - 1).fill(n)).reduce((all, more) => all.concat(more), [])]
        delegate: SoundEffect {
            required property string modelData
            readonly property string name: modelData
            property int turn: 0

            source: `file://${Quickshell.shellPath("sounds")}/${root.style}/${name}.wav`
        }
    }
}

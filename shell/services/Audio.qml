pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Sound out and in, in percent.
Singleton {
    id: root

    readonly property bool available: Pipewire.ready && (sink?.audio ?? null) !== null
    readonly property string why: available ? "" : !Pipewire.ready ? "PipeWire is not running" : "No sound device"

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool hasSource: Pipewire.ready && (source?.audio ?? null) !== null

    readonly property int limit: Config.now.volumeLimit // the highest Pole sets

    // another program can go past 100; Pole shows 0 to 100
    readonly property int volume: percent(sink)
    // past this it can harm your hearing: the last of the bar's three sectors
    readonly property real loud: 200 / 3
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int sourceVolume: percent(source)
    readonly property bool sourceMuted: source?.audio?.muted ?? false

    readonly property list<PwNode> sinks: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSink)
    readonly property list<PwNode> sources: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioSource)

    // the glyph that shows the value, wherever it stands beside one
    readonly property string icon: muted || volume === 0 ? "volumeOff" : volume <= 33 ? "volumeLow" : "volume"

    // What apps play. Pole's own sounds have a stream that is always there (Voices.qml),
    // and Qt gives it no name but the program's
    readonly property list<PwNode> streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream && n.name !== "quickshell")

    // the apps a microphone is sending to
    readonly property list<string> listeners: [...new Set(Pipewire.linkGroups.values
        .filter(g => g.source?.type === PwNodeType.AudioSource && g.target?.isStream)
        .map(g => appOf(g.target)))]

    function percent(node: PwNode): int {
        return Math.max(0, Math.min(100, Math.round((node?.audio?.volume ?? 0) * 100)));
    }
    function nameOf(node: PwNode): string {
        return node?.description || node?.nickname || node?.name || "";
    }
    function appOf(node: PwNode): string {
        return node?.properties["application.name"] || nameOf(node);
    }

    function setVolume(to: int): void {
        if (available)
            sink.audio.volume = Math.max(0, Math.min(limit, to)) / 100;
    }
    // where a step takes it
    function after(from: int, up: bool, small: bool): int {
        const next = Steps.by(from, up, small ? Steps.fine : Config.now.volumeStep);
        return up ? Math.max(from, Math.min(limit, next)) : next;
    }
    // false at the end, where the kerb takes the push
    function step(up: bool, small: bool): bool {
        const to = after(volume, up, small);
        if (!available || to === volume)
            return false;
        setVolume(to);
        return true;
    }
    function mute(on: bool): void {
        if (available)
            sink.audio.muted = on;
    }
    function setSourceVolume(to: int): void {
        if (hasSource)
            source.audio.volume = Math.max(0, Math.min(100, to)) / 100;
    }
    function muteSource(on: bool): void {
        if (hasSource)
            source.audio.muted = on;
    }
    function useSink(node: PwNode): void {
        Pipewire.preferredDefaultAudioSink = node;
    }
    function useSource(node: PwNode): void {
        Pipewire.preferredDefaultAudioSource = node;
    }

    // a node has no volume until something tracks it
    PwObjectTracker {
        objects: [root.sink, root.source, ...root.listenerNodes].filter(n => n)
    }
    readonly property list<PwNode> listenerNodes: Pipewire.linkGroups.values
        .filter(g => g.source?.type === PwNodeType.AudioSource && g.target?.isStream).map(g => g.target)
}

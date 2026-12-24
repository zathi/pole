import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.services
import qs.launcher

// A picture or a recording of a region, a window or a screen. A region and a screen are cut from
// a still of the screen; a window is taken by niri, which has it whole even when
// it is out of view.
// The stills come from grim. Quickshell can copy a screen too, but it asks niri
// for the output once more each time, and Qt crashes at the second (Quickshell
// 0.3.2, Qt 6.12.1).
Scope {
    id: root

    readonly property var modes: ["region", "window", "screen"]
    property string stage // "", then looking, picking, waiting, taking
    property string mode: "region"
    property bool video: false
    property bool sound: false // what the computer plays, in the recording
    property bool microphone: false
    readonly property Recorder recorder: recorder
    property string output
    property rect region // on that screen; the next picture starts from the last one
    property int delay: 0
    property int left: 0 // seconds to wait
    property int times: 0 // a new name each time, so the new still is read
    property bool sees: false // the stills are there
    property string then // save or copy
    property string problem
    property string blind // why there are no stills

    property var windows: []
    property int window: 0
    // of a recording the system asks it
    readonly property var listed: video ? [] : windows
    readonly property string whyNoWindows: video ? "The system asks which window" : !Niri.available ? Niri.why : windows.length === 0 ? "No windows open" : ""
    readonly property bool ready: video ? recorder.found : mode === "window" ? whyNoWindows === "" : sees

    readonly property string opened: Shared.open
    property string before // what was open until then
    onOpenedChanged: {
        const ours = opened === "screenshot" || opened === "record";
        if (ours)
            video = opened === "record";
        if (video && ours && recorder.on) { // the same key ends it
            recorder.stop();
            Qt.callLater(close);
        } else if (ours && stage === "") {
            open();
        } else if (!ours && stage !== "") {
            leave();
        }
        before = opened;
    }
    Component.onCompleted: Shared.offer("screenshot")

    function open(): void {
        const screen = Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0];
        if (output !== screen.name || region.width === 0)
            region = Qt.rect(Math.round(screen.width / 4), Math.round(screen.height / 4), Math.round(screen.width / 2), Math.round(screen.height / 2));
        output = screen.name;
        mode = "region";
        delay = 0;
        sound = Options.sound;
        microphone = Options.microphone;
        problem = "";
        // the one in use first, then by last used
        const used = w => w.is_focused ? Infinity : (w.focus_timestamp?.secs ?? 0) + (w.focus_timestamp?.nanos ?? 0) / 1e9;
        windows = Object.values(Niri.windows).sort((a, b) => used(b) - used(a)).map(Search.windowResult);
        window = 0;
        stage = "looking";
        folding.interval = before === "" ? 0 : Motion.ms(Spec.foldWait) + Motion.morph + Spec.shotClear;
        folding.start();
    }
    function close(): void {
        Shared.hide("screenshot");
        Shared.hide("record");
    }
    function leave(): void {
        stage = "";
        folding.stop();
        clean();
    }
    // what was on the screens does not stay behind
    function clean(): void {
        Quickshell.execDetached(["rm", "-rf", stills]);
    }
    // a still of every screen, before anything of ours is on them
    function look(as: string): void {
        stage = as;
        grim.running = true;
    }
    function stillOf(name: string): string {
        return `file://${stills}/${times}-${name}.ppm`;
    }
    function step(by: int): void {
        if (windows.length > 0)
            window = (window + by + windows.length) % windows.length;
    }
    function nextScreen(by: int): void {
        const all = Quickshell.screens, at = all.findIndex(s => s.name === output);
        output = all[(at + by + all.length) % all.length].name;
    }
    function nextDelay(): void {
        delay = Spec.shotDelays[(Spec.shotDelays.indexOf(delay) + 1) % Spec.shotDelays.length];
    }

    function start(to: string): void {
        if (!ready || stage !== "picking" || (video && to === "copy"))
            return;
        if (video && recorder.on) {
            recorder.stop();
            close();
            return;
        }
        then = to;
        problem = "";
        if (delay > 0) {
            left = delay;
            stage = "waiting";
        } else if (video) {
            record();
        } else if (mode === "window") {
            takeWindow();
        } else {
            take(shots.instances.find(w => w.here));
        }
    }
    function take(from: var): void {
        const saves = then === "save", copy = passing + "/copy.png", path = saves ? newPath(Options.format) : copy;
        from.crop(result => {
            if (stage === "")
                return;
            if (!result || !result.saveToFile(path)) {
                problem = saves ? "It could not be saved" : "It could not be copied";
                stage = "picking";
                return;
            }
            close();
            Chimes.play("shot");
            if (saves)
                saved(path);
            // a png on the clipboard, which every app takes
            if (!saves || Options.copiesToo && (path.endsWith(".png") || result.saveToFile(copy)))
                Paster.copyImage(path.endsWith(".png") ? path : copy);
        });
    }
    function record(): void {
        const screen = Quickshell.screens.find(s => s.name === output);
        const r = mode === "screen" ? Qt.rect(0, 0, screen.width, screen.height) : region;
        close();
        recorder.start(mode === "window" ? "window" : Qt.rect(screen.x + r.x, screen.y + r.y, r.width, r.height), sound, microphone);
    }
    function takeWindow(): void {
        const id = windows[window].window.id, saves = then === "save", path = saves ? newPath("png") : null;
        close();
        Niri.act({ ScreenshotWindow: { id, write_to_disk: saves, show_pointer: Options.pointer, path } });
        if (saves) {
            written.path = path;
            written.running = true;
        } else {
            Chimes.play("shot");
        }
    }

    function saved(path: string): void {
        Shared.captured(`Saved to ${Options.pictures === Options.usualPictures ? "Pictures" : path.split("/").slice(-2)[0]}`);
    }    readonly property string stills: passing + "/stills"
    readonly property string passing: Quickshell.env("XDG_RUNTIME_DIR") + "/pole"
    function newPath(format: string): string {
        return `${Options.pictures}/screenshot_${Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")}.${format}`;
    }

    Recorder {
        id: recorder
        onFailed: why => {
            Shared.show("record", "");
            root.problem = why;
        }
    }

    Process {
        id: grim
        command: ["sh", "-c", `mkdir -p "$1"; umask 077; mkdir -p "$2" || exit; command -v grim > /dev/null || exit 127
            n=$3; dir=$2; c=$4; shift 4; for o; do grim $c -t ppm -o "$o" "$dir/$n-$o.ppm" & all="$all $!"; done
            for p in $all; do wait "$p" || exit 1; done`,
            "sh", Options.pictures, root.stills, root.times + 1, Options.pointer ? "-c" : "", ...Quickshell.screens.map(s => s.name)]
        onExited: code => {
            root.times++;
            root.sees = code === 0;
            if (root.stage === "") // left meanwhile
                root.clean();
            root.blind = code === 0 ? "" : code === 127 ? "It needs grim" : "The screen could not be read";
            if (root.stage === "taking" && root.sees)
                root.take(shots.instances.find(w => w.here));
            else if (root.stage !== "")
                root.stage = "picking";
        }
    }
    // niri answers before the file is there, and it only writes png. A jpg takes the place of it
    Process {
        id: written
        property string path
        readonly property string last: path.replace(/png$/, Options.format)
        command: ["sh", "-c", `for i in $(seq 50); do [ -s "$1" ] && break; sleep .1; done; [ -s "$1" ] || exit 1
            [ "$1" = "$2" ] || { sleep .2; ffmpeg -v error -nostdin -y -i "$1" -q:v 2 "$2" && rm -- "$1"; }`, "sh", path, last]
        onExited: code => {
            if (code === 0) {
                Chimes.play("shot");
                root.saved(last);
            } else
                console.warn("screenshot: niri did not write", path);
        }
    }
    Timer {
        interval: 1000
        repeat: true
        running: root.stage === "waiting" && root.left > 0
        onTriggered: root.left--
    }
    // what was open folds first, so it is not in the picture
    Timer {
        id: folding
        onTriggered: root.look("looking")
    }
    // the count has to leave the screen first
    Timer {
        interval: Spec.shotClear
        running: root.stage === "waiting" && root.left === 0
        onTriggered: {
            if (root.video)
                root.record();
            else if (root.mode === "window")
                root.takeWindow();
            else
                root.look("taking");
        }
    }

    Variants {
        id: shots
        model: root.stage === "" || root.stage === "looking" ? [] : Quickshell.screens

        ShotWindow {
            required property var modelData
            screen: modelData
            shot: root
        }
    }

    IpcHandler {
        target: "screenshot"

        function run(): void {
            Shared.toggle("screenshot");
        }
        function record(): void {
            Shared.toggle("record");
        }
    }
}

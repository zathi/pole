import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.launcher

// One recording at a time, by gpu-screen-recorder. It reads a screen from the
// graphics card, so niri knows of no cast: Shared.recording says it. A window it
// can only have through the portal, and there the system asks which one.
// record.sh has it close the file when it is told to stop and when Pole ends.
Scope {
    id: root

    property string stage // "", then starting, recording, stopping
    readonly property bool on: stage !== ""
    property bool found: false // the program is there
    property bool asks: false // no permission set up: a password each time
    property bool wanted: true // false once stopped by hand
    property string path

    signal failed(string why)

    // where: "window", or a rect in the whole desktop's coordinates
    function start(where: var, sound: bool, microphone: bool): void {
        if (on || !found)
            return;
        path = `${Options.videos}/recording_${Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss")}.mp4`;
        const heard = [...(sound ? ["default_output"] : []), ...(microphone ? ["default_input"] : [])];
        const what = where === "window" ? ["-w", "portal"]
            : ["-w", "region", "-region", `${Math.round(where.width)}x${Math.round(where.height)}+${Math.round(where.x)}+${Math.round(where.y)}`];
        recorder.program = ["sh", Quickshell.shellPath("launcher/record.sh"), Options.videos,
            ...what, "-f", String(Options.fps), "-q", Options.quality, "-cursor", Options.filmsPointer ? "yes" : "no",
            // both in one track, so that any player has them together
            ...(heard.length > 0 ? ["-a", heard.join("|")] : []), "-o", path];
        wanted = true;
        stage = "starting";
        clear.start();
    }
    function stop(): void {
        if (!on)
            return;
        wanted = false;
        if (clear.running) {
            clear.stop();
            stage = "";
            return;
        }
        if (stage === "starting")
            stuck.start();
        else
            stage = "stopping";
        recorder.running = false;
    }

    onStageChanged: Shared.recording = stage === "recording" ? Date.now() : 0
    Connections {
        target: Shared
        function onStopRecording(): void { root.stop(); }
    }

    Process {
        running: true
        // NixOS gives the permission to a copy of the helper, in this folder
        command: ["sh", "-c", "command -v gpu-screen-recorder > /dev/null || exit 127; [ -x /run/wrappers/bin/gsr-kms-server ]"]
        onExited: code => {
            root.found = code !== 127;
            root.asks = code === 1;
            if (root.found)
                Shared.offer("record");
        }
    }
    // our own shapes leave the screen first
    Timer {
        id: clear
        interval: Spec.shotClear
        onTriggered: recorder.running = true
    }
    // while a password is asked it does not listen; nothing is recorded yet to lose
    Timer {
        id: stuck
        interval: Spec.recordStuck
        onTriggered: recorder.signal(10) // SIGUSR1, see record.sh
    }
    Tied {
        id: recorder
        stdinEnabled: true // open while Pole is there
        stderr: SplitParser {
            // it says this once a second, from the first second it records
            onRead: line => {
                if (line.includes("update fps:")) {
                    if (root.stage === "starting" && root.wanted)
                        root.stage = "recording";
                } else if (/gsr (error|warning):/.test(line)) {
                    console.warn(line);
                }
            }
        }
        onExited: code => {
            const was = root.stage;
            stuck.stop();
            root.stage = "";
            if (was === "starting") {
                // you closed the question: 60 for which window, 126 for the password
                if (root.wanted && code !== 60 && code !== 126)
                    root.failed("the recording did not start");
            } else if (code === 0) {
                Shared.finished(`saved to ${Options.videos === Options.usualVideos ? "videos" : root.path.split("/").slice(-2)[0]}`);
            } else {
                root.failed("the recording stopped by itself");
            }
        }
    }
}

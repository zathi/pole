import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.services

// A short tone from one side, then the other.
SettingRow {
    id: root

    property bool found: false

    title: "Try the speakers"
    text: !Audio.available ? Audio.why : !found ? "It needs pw-play, which comes with PipeWire" : "A short tone on one side"
    enabled: Audio.available && found

    Process {
        running: true
        command: ["sh", "-c", "command -v pw-play && command -v ffmpeg"]
        onExited: code => root.found = code === 0
    }
    Tied {
        id: tone
        property string side
    }
    Row {
        spacing: Livery.spaceControls

        Repeater {
            model: ["left", "right"]

            Button {
                required property string modelData
                size: Livery.sizeHeightDense
                text: Pages.capital(modelData)
                enabled: root.enabled && !tone.running
                onClicked: {
                    // a soft tone, with no click at its ends
                    const place = Quickshell.env("XDG_RUNTIME_DIR") + "/pole";
                    tone.program = ["sh", "-c", `mkdir -p "$1" && ffmpeg -v error -nostdin -y -f lavfi -i sine=frequency=440:duration=0.8 \\
                        -af "volume=0.4,afade=t=in:d=0.05,afade=t=out:st=0.6:d=0.2,pan=stereo|$2=c0" "$1/tone.wav" && exec pw-play "$1/tone.wav"`,
                        "sh", place, modelData === "left" ? "c0" : "c1"];
                    tone.running = true;
                }
            }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.config
import qs.settings

// Your settings to another computer and back, through the clipboard. What comes in
// waits to be saved, like any change made here.
Column {
    id: root

    property string answer
    property bool wrong: false

    spacing: Spec.labelGap

    SmallLabel { text: "Your settings" }
    Group {
        width: parent.width

        SettingRow {
            title: "Take them with you"
            text: "All you saved, as text on the clipboard. It is also in ~/.config/pole/settings.json"

            Button {
                text: "Copy settings"
                onClicked: {
                    Quickshell.execDetached(["wl-copy", "--", JSON.stringify(Config.saved, null, 2)]);
                    finish();
                }
            }
        }
        SettingRow {
            title: "Bring them in"
            text: root.answer || "Copy the text there first. Nothing changes until you save"
            error: root.wrong

            Button {
                text: "Paste settings"
                loading: paste.running
                onClicked: paste.running = true
            }
        }
    }
    Process {
        id: paste
        command: ["wl-paste", "--no-newline", "--type", "text"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.answer = Draft.take(text);
                root.wrong = root.answer !== "" && Draft.count === 0 && !root.answer.startsWith("They are");
            }
        }
    }
}

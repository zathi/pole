import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.services
import qs.island

// The thin strip over a game: its frames a second, how hot the processor is, and the
// time. What is not known is not there.
Row {
    id: root

    required property string app // the game's app id
    property int fps: -1 // -1 when unknown

    anchors.centerIn: parent
    spacing: Livery.spacePanel

    component Value: Mono {
        color: Livery.textPrimary
    }

    Value {
        // room for three digits, so the others stay still
        text: `${String(root.fps).padStart(3)} FPS`
        visible: root.fps >= 0
    }
    Value {
        text: `${Cpu.degrees}°`
        visible: Cpu.degrees > 0
    }
    Value { text: Agenda.time(Agenda.now) }

    // one counter for each game: another one here starts another
    Variants {
        model: root.app ? [root.app] : []

        Tied {
            required property string modelData

            program: ["pole-frames", modelData]
            running: true
            stdout: SplitParser { onRead: line => root.fps = parseInt(line) }
            onExited: root.fps = -1
        }
    }

    Component.onCompleted: Cpu.users++
    Component.onDestruction: Cpu.users--
}

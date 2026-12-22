pragma Singleton

import Quickshell
import Quickshell.Io
import qs.services
import qs.island

// The graphics card's temperature, read only while something shows it.
Singleton {
    id: root

    property int users: 0
    property int degrees: 0 // 0 when unknown

    Tied {
        program: ["nvidia-smi", "--query-gpu=temperature.gpu", "--format=csv,noheader", "-l", Spec.gpuEvery]
        running: root.users > 0
        stdout: SplitParser { onRead: line => root.degrees = parseInt(line) || 0 }
        onExited: root.degrees = 0
    }
}

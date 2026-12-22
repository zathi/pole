import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    // Phase 0 placeholder: proves that a layer-shell surface appears. It follows no
    // design, so it takes its colours from the system palette. Removed in Phase 1.
    PanelWindow {
        anchors.bottom: true
        anchors.right: true
        implicitWidth: label.implicitWidth * 2
        implicitHeight: label.implicitHeight * 2
        exclusionMode: ExclusionMode.Ignore
        color: palette.window

        WlrLayershell.namespace: "pole-placeholder"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        SystemPalette {
            id: palette
        }

        Text {
            id: label
            anchors.centerIn: parent
            text: "pole"
            color: palette.windowText
        }
    }

    IpcHandler {
        target: "test"

        function ping(): string {
            return "pong";
        }
    }
}

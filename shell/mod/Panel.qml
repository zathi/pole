import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.mod

// A stand-in for the panel, in the middle of the screen. The keyboard is not here but
// in Catcher.qml.
LazyLoader {
    id: root

    required property string name

    active: Shared.open === name

    PanelWindow {
        id: window

        readonly property real k: screen ? Math.min(screen.width, screen.height) / Spec.design : 1

        screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "pole-mod"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            // on release, as the launcher: see launcher/Floating.qml
            onReleased: Shared.hide(root.name)
        }
        Rectangle {
            anchors.centerIn: parent
            width: Spec.width
            height: Spec.height
            radius: Spec.radius
            scale: window.k
            color: Livery.bgFloat

            MouseArea { anchors.fill: parent } // clicks on it stay on it
            Label {
                anchors.centerIn: parent
                text: "Mod panel, not drawn yet"
            }
        }
    }
}

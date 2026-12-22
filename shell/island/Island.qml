import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.island

// A stand-in until Phase 3: it only lends its shape to a guest, so the launcher
// and the dialogs can be built before the island is.
Scope {
    LazyLoader {
        active: Shared.guest !== null

        PanelWindow {
            id: window

            readonly property Guest guest: Shared.guest
            property bool dark: true // black in every theme, and the kit follows

            screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-island"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: guest?.keyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Rectangle {
                anchors.fill: parent
                color: Dark.bgFloat
                opacity: window.guest?.dims ?? 0
            }
            MouseArea {
                anchors.fill: parent
                onClicked: if (window.guest && !window.guest.holds) window.guest.dismissed()
            }
            FocusScope {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Spec.top
                width: body.width
                height: body.height
                focus: true
                Keys.onEscapePressed: window.guest?.dismissed()

                Rectangle {
                    id: body

                    property bool grown: false

                    width: grown && window.guest ? window.guest.width : Spec.restWidth
                    height: grown && window.guest ? window.guest.height : Spec.restHeight
                    radius: grown && window.guest ? window.guest.radius : Spec.restRadius
                    color: Dark.bgFloat
                    clip: true
                    Component.onCompleted: grown = true
                    Behavior on width { Morph {} }
                    Behavior on height { Morph {} }
                    Behavior on radius { Morph {} }

                    MouseArea { anchors.fill: parent } // clicks on it stay on it
                    Loader {
                        anchors.fill: parent
                        focus: true
                        sourceComponent: window.guest?.content ?? null
                    }
                }
            }
        }
    }
}

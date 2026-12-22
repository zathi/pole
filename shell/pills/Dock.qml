import QtQuick
import Quickshell
import qs
import qs.kit
import qs.pills

// The launcher, then the apps with their own icons.
Base {
    id: root

    property string output
    property string pointed // the app under the pointer
    readonly property int at: Apps.keys.indexOf(pointed)

    implicitWidth: row.width + 2 * Spec.dockPadding
    implicitHeight: Spec.dockHeight

    Behavior on implicitWidth {
        enabled: root.rise > 0
        Morph {}
    }

    Row {
        id: row
        anchors.centerIn: parent

        Item {
            width: Spec.cell
            height: Spec.cell

            Icon {
                anchors.centerIn: parent
                name: "apps"
                color: !launcher.enabled ? Dark.textDisabled : launcher.containsMouse ? Dark.textPrimary : Dark.textSecondary
            }
            MouseArea {
                id: launcher
                anchors.fill: parent
                enabled: Shared.offered.launcher ?? false // until it exists
                hoverEnabled: true
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (Shared.open === "launcher")
                        return Shared.hide("launcher");
                    // it opens over the dock it was asked from
                    Shared.show("launcher", "dock");
                    Shared.output = root.output;
                }
            }
        }
        Item {
            width: Spec.hairline + 2 * Spec.lineGap
            height: Spec.cell
            visible: apps.count > 0

            Rectangle {
                anchors.centerIn: parent
                width: Spec.hairline
                height: Spec.dockLine
                color: Dark.lineHairline
            }
        }
        Repeater {
            id: apps
            model: ScriptModel { values: Apps.keys }

            DockApp {
                required property string modelData
                required property int index

                app: Apps.all[modelData] ?? null
                output: root.output
                near: root.at < 0 ? -1 : Math.abs(index - root.at)
                onPointed: on => {
                    if (on)
                        root.pointed = modelData;
                    else if (root.pointed === modelData)
                        root.pointed = "";
                }
            }
        }
    }
}

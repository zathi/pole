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
    // the settings' banner shows what is not saved yet
    property int icon: Spec.icons[Options.icons]
    property bool grows: Options.grows
    property string shows: Options.shows
    lit: Options.lit
    readonly property var keys: Apps.on(output, shows)
    readonly property int at: grows ? keys.indexOf(pointed) : -1

    readonly property real full: row.width + 2 * Spec.dockPadding // where it is going
    implicitWidth: full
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
                color: !launcher.enabled ? root.ink.textDisabled : launcher.containsMouse ? root.ink.textPrimary : root.ink.textSecondary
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
                color: root.ink.lineHairline
            }
        }
        Repeater {
            id: apps
            model: ScriptModel { values: root.keys }

            DockApp {
                required property string modelData
                required property int index

                app: Apps.all[modelData] ?? null
                output: root.output
                icon: root.icon
                ink: root.ink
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

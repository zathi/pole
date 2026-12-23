import QtQuick
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// What the search finds, in tiles, one for each group: with the words, for the choices
// that change what is found.
Item {
    id: root

    property string hint
    property string glyph
    property var rows: [] // [icon of an app, glyph, words, group]
    property string name // of the group, when they have none
    property bool upright: false

    readonly property var ink: Ink.shell
    readonly property var groups: rows.reduce((all, row) => {
        const name = ({ App: "Apps", Window: "Windows", File: "Files", Switch: "Actions" })[row[3]] ?? root.name;
        const last = all.find(g => g.name === name);
        if (last)
            last.rows.push(row);
        else
            all.push({ name, rows: [row] });
        return all;
    }, [])
    readonly property int across: upright ? 1 : Math.min(LauncherSpec.abreast, Math.max(1, groups.length))
    readonly property real k: Math.min(1, height / body.implicitHeight)

    Column {
        id: body
        anchors.horizontalCenter: parent.horizontalCenter
        scale: root.k
        transformOrigin: Item.Top
        width: Math.min(LauncherSpec.wide, root.width / root.k)
        spacing: LauncherSpec.gap

        component Tile: Rectangle {
            radius: LauncherSpec.radius
            color: root.ink.bgGroup
            border.width: Spec.line
            border.color: root.ink.lineHairline
        }

        Tile {
            width: parent.width
            height: LauncherSpec.field
            Icon {
                id: sign
                x: LauncherSpec.inset
                anchors.verticalCenter: parent.verticalCenter
                name: root.glyph
                color: root.ink.textBody
            }
            Label {
                x: sign.x + sign.width + Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeBodyTouch
                color: root.ink.textTertiary
                text: root.hint
            }
        }
        Grid {
            id: grid
            columns: root.across
            spacing: LauncherSpec.gap

            Repeater {
                model: root.groups

                Tile {
                    id: group

                    required property var modelData
                    width: (body.width - (root.across - 1) * grid.spacing) / root.across
                    height: lines.y + lines.height + LauncherSpec.bottom

                    Label {
                        x: LauncherSpec.inset
                        y: LauncherSpec.top
                        height: LauncherSpec.title
                        verticalAlignment: Text.AlignVCenter
                        color: root.ink.textTertiary
                        text: group.modelData.name
                    }
                    Column {
                        id: lines
                        x: LauncherSpec.bottom
                        y: LauncherSpec.top + LauncherSpec.title
                        width: parent.width - 2 * x
                        spacing: LauncherSpec.rowGap

                        Repeater {
                            model: group.modelData.rows

                            Item {
                                id: line

                                required property var modelData
                                width: lines.width
                                height: LauncherSpec.row

                                Rectangle {
                                    id: square
                                    x: LauncherSpec.top
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: LauncherSpec.square
                                    height: width
                                    radius: LauncherSpec.squareRadius
                                    color: root.ink.bgHover

                                    Launcher.AppIcon {
                                        anchors.centerIn: parent
                                        width: Launcher.Spec.icon
                                        height: width
                                        name: line.modelData[0]
                                        visible: name !== ""
                                    }
                                    Icon {
                                        anchors.centerIn: parent
                                        name: line.modelData[1]
                                        color: root.ink.textBody
                                        visible: line.modelData[0] === ""
                                    }
                                }
                                Label {
                                    x: square.x + square.width + Livery.spaceControls
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - x
                                    elide: Text.ElideRight
                                    type: Livery.typeBodyTouch
                                    color: root.ink.textPrimary
                                    text: line.modelData[2]
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

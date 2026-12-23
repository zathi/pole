import QtQuick
import qs
import qs.kit
import qs.settings

// The launcher as it opens, in one of its looks. Going to the other, the sheet comes
// apart and each part goes to its tile. In a thumbnail its words are bars.
Item {
    id: root

    property string layout: "current"
    property bool moves: false
    property bool bars: false
    property real k: 1 // how small

    readonly property var plan: LauncherSpec.looks[layout] ?? LauncherSpec.looks.current
    readonly property bool tiles: plan.tiles
    readonly property var ink: Ink.shell

    width: Math.round(plan.size[0] * k)
    height: Math.round(plan.size[1] * k)
    Behavior on width { enabled: root.moves; Morph {} }
    Behavior on height { enabled: root.moves; Morph {} }

    component Part: SketchPart {
        moves: root.moves
        color: "transparent"
    }
    // a tile, or a part of the sheet
    component Block: Part {
        property bool plate: root.tiles
        color: plate ? root.ink.bgGroup : Qt.alpha(root.ink.bgGroup, 0)
        border.width: Spec.line
        border.color: root.tiles ? root.ink.lineHairline : Qt.alpha(root.ink.lineHairline, 0)
        Behavior on color { enabled: root.moves; ColorAnimation { duration: Motion.fade } }
        Behavior on border.color { enabled: root.moves; ColorAnimation { duration: Motion.fade } }
    }
    component Words: Item {
        id: words
        property var at: [0, 0]
        property string text
        property real size: Livery.typeBodyPointer.size
        property color ink: root.ink.textTertiary
        property bool faint: true // the bar of what is less than a name

        x: at[0]
        y: at[1]
        width: root.bars ? text.length * LauncherSpec.letter : label.implicitWidth * size / Livery.typeBodyPointer.size // where it is going, not on its way
        height: LauncherSpec.line
        Behavior on x { enabled: root.moves; Morph {} }
        Behavior on y { enabled: root.moves; Morph {} }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: LauncherSpec.bar
            radius: height / 2
            color: words.faint ? root.ink.textDisabled : words.ink
            visible: root.bars
        }
        Label {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            transformOrigin: Item.Left
            grow: 1
            scale: words.size / Livery.typeBodyPointer.size
            color: words.ink
            text: words.text
            visible: !root.bars
            Behavior on scale { enabled: root.moves; Morph {} }
        }
    }
    component Sign: Item {
        id: sign
        property var at: [0, 0]
        property string name
        property real size: LauncherSpec.glyph
        property real point: LauncherSpec.point
        property color ink: root.ink.textSecondary

        x: at[0]
        y: at[1]
        width: size
        height: size
        Behavior on x { enabled: root.moves; Morph {} }
        Behavior on y { enabled: root.moves; Morph {} }

        Rectangle {
            anchors.centerIn: parent
            width: sign.point
            height: width
            radius: LauncherSpec.pointRadius
            color: root.ink.textDisabled
            visible: root.bars
        }
        Icon {
            anchors.centerIn: parent
            name: sign.name
            size: sign.size
            color: sign.ink
            visible: !root.bars
        }
    }

    Item {
        scale: root.width / root.plan.size[0]
        transformOrigin: Item.TopLeft

        Part {
            at: [0, 0, root.plan.size[0], root.plan.size[1]]
            there: !root.tiles
            radius: root.plan.radius
            color: root.ink.bgFloat
            border.width: Spec.line
            border.color: root.ink.lineHairline
        }
        Part { at: root.plan.line; there: !root.tiles; color: root.ink.lineHairline }
        Part { at: root.plan.line2; there: !root.tiles; color: root.ink.lineHairline }

        Block {
            at: root.plan.search
            radius: root.plan.radius
            Sign { at: root.plan.glyph; name: "search" }
            Words { at: root.plan.hint; size: root.plan.hintSize; text: "Apps, files, settings, actions" }
        }
        Words {
            at: root.plan.pinned
            size: root.plan.small
            text: "Pinned"
            opacity: root.tiles ? 0 : 1
            Behavior on opacity { enabled: root.moves; NumberAnimation { duration: Motion.fade } }
        }
        Repeater {
            model: LauncherSpec.pins

            Block {
                id: pin
                required property int index
                required property var modelData
                at: root.plan.pins[index]
                radius: root.plan.pinRadius
                plate: true

                Sign {
                    at: root.plan.app
                    name: pin.modelData[0]
                    size: root.plan.appSize
                    point: size
                    ink: root.ink.textPrimary
                }
                Words {
                    id: name
                    at: [(root.plan.pins[pin.index][2] - width) / 2, root.plan.name]
                    size: root.plan.nameSize
                    text: pin.modelData[1]
                    ink: root.ink.textPrimary
                    faint: false
                }
            }
        }
        Block {
            at: root.plan.list
            radius: root.plan.radius
            Words { at: root.plan.label; size: root.plan.small; text: "Recent" }
            Repeater {
                model: LauncherSpec.recent

                Part {
                    id: row
                    required property int index
                    required property var modelData
                    at: root.plan.rows[index]
                    radius: root.plan.rowRadius
                    color: index === LauncherSpec.marked ? root.ink.bgHover : "transparent"

                    Part {
                        at: root.plan.square
                        there: root.tiles
                        radius: LauncherSpec.squareRadius
                        color: root.ink.bgControl
                    }
                    Sign {
                        at: [root.plan.square[0] + root.plan.icon[0], root.plan.square[1] + root.plan.icon[1]]
                        name: row.modelData[0]
                        size: root.plan.iconSize
                    }
                    Words {
                        at: root.plan.word
                        size: root.plan.wordSize
                        text: row.modelData[1]
                        ink: root.ink.textPrimary
                        faint: false
                    }
                    Words { at: root.plan.when; size: root.plan.small; text: row.modelData[2] }
                }
            }
        }
        Block {
            at: root.plan.foot
            radius: root.plan.radius
            Words { at: root.plan.signs; size: root.plan.footSize; text: "=  Calculate    >  Actions    /  Files    @  Windows" }
            Words { at: root.plan.esc; size: root.plan.footSize; text: "Esc  Close" }
        }
    }
}

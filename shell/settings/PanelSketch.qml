import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.settings

// The panel that Mod opens, in one of its layouts. Going to another, each part moves to
// its new place.
Item {
    id: root

    property string layout: "mosaic"
    property bool moves: false
    property string clock: "24"
    property var date: new Date()
    property real k: 1 // how small

    readonly property var plan: PanelSpec.layouts[layout] ?? PanelSpec.layouts.mosaic
    readonly property var ink: Ink.shell
    readonly property var time: Dates.hour(date, clock === "12").split(" ")[0].split(":") // no room for am and pm

    width: Math.round(plan.size[0] * k)
    height: Math.round(plan.size[1] * k)
    Behavior on width { enabled: root.moves; Morph {} }
    Behavior on height { enabled: root.moves; Morph {} }

    // a place of the plan, and the way to it
    component Part: Rectangle {
        id: part
        property var at: [0, 0, 0, 0]
        property bool there: true
        x: at[0]
        y: at[1]
        width: at[2] ?? 0
        height: at[3] ?? 0
        opacity: there ? 1 : 0
        visible: opacity > 0
        Behavior on x { enabled: root.moves; Morph {} }
        Behavior on y { enabled: root.moves; Morph {} }
        Behavior on width { enabled: root.moves; Morph {} }
        Behavior on height { enabled: root.moves; Morph {} }
        Behavior on opacity { enabled: root.moves; NumberAnimation { duration: Motion.fade } }
    }
    component Block: Part {
        property string part
        at: root.plan[part]
        there: !root.plan.gone.includes(part)
        radius: PanelSpec.radius
        color: root.ink.bgGroup
        border.width: Spec.line
        border.color: root.ink.lineHairline
        clip: true
    }
    component Line: Part {
        radius: height / 2
        color: root.ink.textPrimary
    }
    component Track: Sectors {
        height: PanelSpec.trackHeight
        gap: PanelSpec.trackGap
        radius: height / 2
        Behavior on x { enabled: root.moves; Morph {} }
        Behavior on y { enabled: root.moves; Morph {} }
        Behavior on width { enabled: root.moves; Morph {} }
    }
    component Figures: Label {
        grow: 1
        type: Object.assign({}, Livery.typeDisplayLPointer, { size: PanelSpec.figures, tracking: PanelSpec.figuresTracking })
        lineHeight: PanelSpec.figuresLine
        lineHeightMode: Text.FixedHeight
        // on the picture the words are light in every theme
        readonly property var ink: root.layout === "wide" ? Dark : root.ink
        Behavior on x { enabled: root.moves; Morph {} }
        Behavior on y { enabled: root.moves; Morph {} }
    }

    Item {
        scale: root.k
        transformOrigin: Item.TopLeft

        Block {
            part: "search"
            Line { at: PanelSpec.point; color: root.ink.textDisabled }
            Line { at: PanelSpec.words; color: root.ink.textDisabled }
        }
        Block {
            part: "clock"
            Line {
                at: root.plan.clockName
                color: root.plan.stacked ? root.ink.textPrimary : root.ink.textDisabled
            }
        }
        Block {
            part: "day"
            Line { at: PanelSpec.dayName }
            Repeater {
                model: PanelSpec.hourLines
                Rectangle {
                    required property real modelData
                    x: PanelSpec.hourLine[0]
                    y: modelData
                    width: PanelSpec.hourLine[1]
                    height: Spec.line
                    color: root.ink.lineDefault
                }
            }
            Repeater {
                model: PanelSpec.events
                Part {
                    required property var modelData
                    at: modelData
                    radius: PanelSpec.appRadius
                    color: root.ink.bgHover
                }
            }
            Line { at: PanelSpec.now }
        }
        Block {
            id: cover
            part: "cover"

            ClippingRectangle {
                anchors.fill: parent
                radius: parent.radius
                color: root.ink.bgControl

                Backdrop { sourceSize.width: PanelSpec.coverWidth }
                Rectangle {
                    width: parent.width
                    height: PanelSpec.coverShade
                    anchors.bottom: parent.bottom
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.alpha(Dark.bgGround, 0) }
                        GradientStop { position: 1; color: Qt.alpha(Dark.bgGround, Spec.heroShadeBottom) }
                    }
                }
                Line { at: root.plan.title; color: Dark.textPrimary }
                Track {
                    x: root.plan.track[0]
                    y: root.plan.track[1]
                    width: root.plan.track[2]
                    value: PanelSpec.played
                    lit: Dark.textPrimary
                    unlit: Dark.lineDefault
                }
                Line {
                    at: [root.plan.play[0], root.plan.play[1], PanelSpec.playSize, PanelSpec.playSize]
                    color: Qt.alpha(Dark.textPrimary, PanelSpec.playGround)
                }
            }
        }
        Figures {
            id: hours
            x: root.plan.hours[0]
            y: root.plan.hours[1] + PanelSpec.figuresLift
            color: ink.textPrimary
            text: root.time[0]
        }
        // under the hours, or after them
        Figures {
            x: root.plan.stacked ? root.plan.minutes[0] : root.plan.hours[0] + hours.implicitWidth
            y: root.plan.minutes[1] + PanelSpec.figuresLift
            color: root.plan.stacked ? ink.textSecondary : ink.textPrimary
            text: (root.plan.stacked ? "" : ":") + root.time[1]
        }

        Block {
            part: "list"
            Line { at: PanelSpec.name; there: root.plan.listName }
            Repeater {
                model: root.plan.rows.length

                Part {
                    id: row
                    required property int index
                    at: root.plan.rows[index]
                    there: index < root.plan.seen
                    color: "transparent"

                    Rectangle {
                        width: PanelSpec.app
                        height: PanelSpec.app
                        radius: PanelSpec.appRadius
                        color: root.ink.bgHover
                    }
                    Line { at: PanelSpec.who }
                    Line { at: PanelSpec.what; color: root.ink.textDisabled }
                }
            }
        }
        Repeater {
            model: root.plan.buttons.length

            Block {
                id: button
                required property int index
                at: root.plan.buttons[index]
                there: true

                Rectangle {
                    x: PanelSpec.discIn
                    y: PanelSpec.discIn
                    width: PanelSpec.disc
                    height: PanelSpec.disc
                    radius: height / 2
                    color: button.index === PanelSpec.off ? root.ink.bgHover : root.ink.textPrimary
                }
                Line { at: root.plan.label }
            }
        }
        Block { part: "levels2" }
        Block { part: "levels" }
        Repeater {
            model: PanelSpec.values

            Item {
                id: level
                required property int index
                required property real modelData

                Line { at: root.plan.levelNames[level.index].concat(PanelSpec.levelName) }
                Track {
                    x: root.plan.tracks[level.index][0]
                    y: root.plan.tracks[level.index][1]
                    width: root.plan.tracks[level.index][2]
                    value: level.modelData
                    lit: root.ink.textPrimary
                    unlit: root.ink.lineDefault
                }
            }
        }
    }
}

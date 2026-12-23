import QtQuick
import qs
import qs.kit

// Part 1: livery's twelve shapes, its type and its colours.
Rectangle {
    id: root

    // sizes of the samples, as drawn on board 08
    readonly property int sample: 120
    readonly property size panelSample: Qt.size(110, 56)
    readonly property int sliderSample: 90

    property real level: 0.8
    property int replays: 0 // each one plays every moment once
    readonly property real cell: (width - 2 * Livery.spaceSection - 5 * Livery.spacePanel) / 6

    function replay(): void {
        replays++;
        chequer.play();
        strip.play();
        rim.on = panel.open = false;
        back.restart();
    }

    function push(by: real): void {
        if (level + by > 1 + 1e-6 && level >= 1)
            kerb.step();
        else
            level = Math.max(0, Math.min(1, level + by));
    }

    implicitHeight: column.height + 2 * Livery.spaceSection
    color: Livery.bgGround

    Component.onCompleted: {
        chequer.shown = true;
        strip.shown = true;
    }

    Keys.onPressed: event => {
        const keys = {
            [Qt.Key_R]: () => replay(),
            [Qt.Key_Left]: () => push(-0.05),
            [Qt.Key_Right]: () => push(0.05)
        };
        if (!keys[event.key])
            return;
        keys[event.key]();
        event.accepted = true;
    }
    Keys.onReleased: event => {
        if (!event.isAutoRepeat)
            kerb.release();
    }

    Timer {
        id: back
        interval: Livery.durationMorph + Livery.durationContentFade
        onTriggered: rim.on = panel.open = true
    }

    component Mid: Item {
        default property alias content: holder.data
        width: holder.childrenRect.width
        height: parent?.height ?? 0
        Item {
            id: holder
            width: childrenRect.width
            height: childrenRect.height
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Column {
        id: column
        x: Livery.spaceSection
        y: Livery.spaceSection
        width: parent.width - 2 * Livery.spaceSection
        spacing: Livery.spaceSection

        Label {
            type: Livery.typeLabelPointer
            color: Livery.textTertiary
            text: "R replay · ← → kerb"
        }

        Grid {
            columns: 6
            columnSpacing: Livery.spacePanel
            rowSpacing: Livery.spaceGroup

            Cell {
                width: root.cell
                name: "Point"
                note: "On, off, and each flag"
                Mid {
                    Row {
                        spacing: Livery.spaceIconLabel
                        Point {}
                        Point { on: false }
                        Point { flag: Livery.signalCritical }
                        Point { flag: Livery.signalCaution }
                        Point { flag: Livery.signalOk }
                        Point { flag: Livery.signalAsk }
                        Point { flag: Livery.signalSelect }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Sectors"
                note: "0, 40 and 100 %"
                Mid {
                    Column {
                        spacing: Livery.spaceControls
                        Sectors { value: 0 }
                        Sectors { value: 0.4 }
                        Sectors { value: 1 }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Ruler"
                note: "A night schedule, and the day at 10:30"
                Mid {
                    Column {
                        spacing: Livery.spaceControls
                        Ruler { to: 7; lit: Livery.signalNight }
                        Ruler { to: 10.5 }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Ring"
                note: "Banded, plain, empty"
                Mid { Ring { banded: true; flag: Livery.signalCritical } }
                Mid { Ring {} }
                Mid { Ring { empty: true } }
            }

            Cell {
                width: root.cell
                name: "Rim"
                note: "Blue: a message"
                Mid {
                    Item {
                        width: root.sample
                        height: Livery.sizeHeightDense

                        Rim {
                            id: rim
                            anchors.fill: parent
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: height / 2
                            color: Livery.bgFloat
                        }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Chequer"
                note: "Once, two seconds"
                Mid {
                    Item {
                        width: chequer.width
                        height: chequer.height
                        Chequer { id: chequer }
                    }
                }
                Mid {
                    Item {
                        width: Spec.chequer
                        height: 2 * Spec.chequerSquare
                        Chequer {
                            id: strip
                            width: parent.width
                            height: parent.height
                            radius: Spec.sectorRadius
                        }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Bracket"
                note: "The one in force"
                Mid {
                    Item {
                        width: root.sample
                        height: Livery.sizeHeightDense

                        Bracket { anchors.verticalCenter: parent.verticalCenter }
                        Label {
                            x: Livery.spacePanel
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Work"
                        }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Kerb"
                note: "Drag past the end, or hold →"
                Mid {
                    Item {
                        width: root.sliderSample + Spec.sectorGap + Spec.kerbMax
                        height: Livery.sizeTargetPointer

                        Sectors {
                            id: slider
                            width: root.sliderSample
                            anchors.verticalCenter: parent.verticalCenter
                            value: root.level
                        }
                        Kerb {
                            id: kerb
                            anchors.left: slider.right
                            anchors.leftMargin: Spec.sectorGap
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        MouseArea {
                            anchors.fill: parent
                            preventStealing: true
                            onPositionChanged: event => {
                                root.level = Math.max(0, Math.min(1, event.x / slider.width));
                                kerb.push(event.x - slider.width);
                            }
                            onReleased: kerb.release()
                        }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Pill"
                note: "A difference, a count"
                Mid { Label { color: Livery.textTertiary; text: "Boot" } }
                Mid { Pill { text: "−0.4" } }
                Mid { Pill { text: "3" } }
            }

            Cell {
                width: root.cell
                name: "Panel"
                note: "Slides from its edge"
                ground: "transparent"
                Mid {
                    Item {
                        width: root.panelSample.width
                        height: root.panelSample.height
                        Panel {
                            id: panel
                            anchors.fill: parent
                        }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Well"
                note: "Rows that belong together"
                ground: Livery.bgPanel
                Mid {
                    Well {
                        width: root.sample
                        Item { width: 1; height: Livery.sizeTargetPointer }
                        Item { width: 1; height: Livery.sizeTargetPointer }
                    }
                }
            }

            Cell {
                width: root.cell
                name: "Heartbeat"
                note: "Live, and still"
                Mid { Heartbeat {} }
                Mid { Heartbeat { beating: false } }
            }
        }

        Row {
            width: parent.width
            spacing: Livery.spaceSection

            Column {
                id: types
                spacing: Livery.spaceIconLabel

                Repeater {
                    model: [
                        ["Display S", Livery.typeDisplaySPointer],
                        ["Section", Livery.typeSectionPointer],
                        ["Title", Livery.typeTitlePointer],
                        ["Body", Livery.typeBodyPointer],
                        ["Caption", Livery.typeCaptionPointer],
                        ["Label 16:00", Livery.typeLabelPointer]
                    ]

                    Label {
                        required property var modelData
                        type: modelData[1]
                        text: modelData[0]
                    }
                }
            }

            Grid {
                id: swatches
                readonly property int side: 168
                columns: Math.max(1, Math.floor((parent.width - types.width - Livery.spaceSection) / side))
                rowSpacing: Livery.spaceControls

                Repeater {
                    model: Object.keys(Livery.palette).filter(key => /^(bg|text|line|signal)\./.test(key))

                    Row {
                        id: swatch
                        required property string modelData
                        width: swatches.side
                        spacing: Livery.spaceIconLabel

                        Rectangle {
                            width: Livery.sizeHeightKey
                            height: width
                            radius: Livery.radiusKey
                            color: Livery.palette[swatch.modelData]
                            border.width: Spec.line
                            border.color: Livery.lineDefault
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            type: Livery.typeLabelPointer
                            color: Livery.textSecondary
                            text: swatch.modelData
                        }
                    }
                }
            }
        }
    }
}

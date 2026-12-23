import QtQuick
import qs
import qs.kit
import qs.island

// How much you listened this week, and to whom.
Item {
    id: root

    readonly property var week: Listening.week
    readonly property real most: Math.max(1, ...week.days)
    readonly property int today: (new Date().getDay() + 6) % 7
    readonly property real change: Listening.total - week.before

    Component.onCompleted: Listening.turn()

    EmptyState {
        anchors.centerIn: parent
        text: "Nothing played this week"
        visible: !Listening.any
    }
    Item {
        anchors.fill: parent
        visible: Listening.any

        Column {
            spacing: Livery.spaceChip

            Mono { text: "This week" }
            Words {
                type: Livery.typeDisplaySPointer
                text: Listening.write(Listening.total)
            }
            Words {
                type: Livery.typeCaptionPointer
                color: Livery.textTertiary
                text: root.week.before === 0 ? "Nothing last week"
                    : `${root.change < 0 ? "−" : "+"}${Listening.write(Math.abs(root.change))} on last week`
            }
        }
        Row {
            id: bars
            anchors.bottom: parent.bottom
            spacing: (Spec.half - 7 * Spec.barWidth) / 6

            Repeater {
                model: 7

                Column {
                    id: bar
                    required property int index
                    readonly property bool now: index === root.today

                    spacing: Livery.spaceIconLabel

                    Item {
                        width: Spec.barWidth
                        height: Spec.bars

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: Math.max(Livery.spaceChip, parent.height * root.week.days[bar.index] / root.most)
                            radius: Livery.spaceChip
                            color: bar.now ? Livery.textPrimary : Livery.lineDefault
                        }
                    }
                    Mono {
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: bar.now ? Livery.textPrimary : Livery.textTertiary
                        text: Dates.days[bar.index]
                    }
                }
            }
        }

        Mono {
            id: heading
            x: parent.width - Spec.half
            text: "Most played"
            visible: Listening.top.length > 0
        }
        Column {
            x: heading.x
            y: heading.height + Livery.spaceControls
            width: Spec.half

            Repeater {
                model: Listening.top

                Item {
                    id: row
                    required property var modelData
                    required property int index

                    width: Spec.half
                    height: Spec.artistRow

                    Mono {
                        id: place
                        anchors.verticalCenter: parent.verticalCenter
                        width: Livery.spacePanel
                        text: row.index + 1
                    }
                    Cover {
                        id: art
                        x: place.width + Livery.spaceIconLabel
                        anchors.verticalCenter: parent.verticalCenter
                        side: Spec.smallCover
                        radius: Spec.smallCoverRadius
                        source: row.modelData.cover
                    }
                    Words {
                        x: art.x + (art.there ? art.width + Livery.spaceControls : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        width: time.x - x - Livery.spaceIconLabel
                        elide: Text.ElideRight
                        text: row.modelData.name
                    }
                    Mono {
                        id: time
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: Listening.write(row.modelData.seconds)
                    }
                }
            }
        }
    }
}

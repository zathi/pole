import QtQuick
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.kit as Kit
import qs.island as Island
import qs.panels

// One notification on its app's tile, or the newest of a folded app, with how many there are.
Control {
    id: root

    property Notification note
    property string when
    property bool fresh: false // it came since the panel was last open
    property bool critical: false // this one, or one of those folded here
    property int more: 0 // how many are folded here
    property bool same: false // all of those are from one person
    property bool torn: false // on its way out

    readonly property var actions: more > 0 ? [] : note?.actions.filter(a => a.identifier !== "default" && a.identifier !== "inline-reply" && a.text) ?? []
    readonly property bool ready: note?.hints["category"] === "transfer.complete"
    readonly property var said: Island.Notes.said(note)
    // folded, the message goes up and the second line counts the others
    readonly property string title: more > 0 ? Island.Notes.whole(note) : said.title
    readonly property string under: more === 0 ? said.under
        : [said.app, `${more - 1} more` + (same && said.from ? ` from ${said.from}` : "")].filter(t => t).join(" · ")

    signal dismissed

    width: parent?.width ?? 0
    implicitHeight: top.height + (extra.visible ? extra.height + Spec.noteGap : 0) + 2 * Spec.noteInset
    radius: Livery.radiusControlL
    interactive: !torn
    // the same row may show the next one after it
    onTornChanged: torn ? own.pull() : own.reset()
    Component.onCompleted: if (torn) own.pull()
    Accessible.role: Accessible.ListItem
    Accessible.name: `${title}, ${under}`

    Item {
        anchors.fill: parent
        anchors.leftMargin: Spec.noteAir
        anchors.rightMargin: Spec.noteAir
        opacity: own.remains

        Item {
            id: top
            y: Spec.noteInset
            width: parent.width
            height: Math.max(icon.height, words.height)

            Island.NoteIcon {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                note: root.note
                flag: root.critical ? Livery.signalCritical : root.fresh ? Livery.signalAsk : "transparent"
            }
            Column {
                id: words
                x: icon.width + Spec.noteText
                anchors.verticalCenter: parent.verticalCenter
                width: side.x - Livery.spaceControls - x

                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    type: Livery.typeTitlePointer
                    text: root.title
                }
                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    wrapMode: Text.Wrap
                    maximumLineCount: Spec.bodyLines
                    color: Livery.textSecondary
                    text: root.under
                    visible: text !== ""
                }
            }
            Row {
                id: side
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Livery.spaceIconLabel

                // under the pointer the time is the way to dismiss it
                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(time.width, close.width)
                    height: close.height

                    Label {
                        id: time
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        color: Livery.textTertiary
                        text: root.when
                        opacity: close.shown ? 0 : 1
                    }
                    Control {
                        id: close
                        readonly property bool shown: root.hovered || hovered || root.ringed
                        anchors.right: parent.right
                        implicitWidth: Livery.sizeHeightDense
                        implicitHeight: Livery.sizeHeightDense
                        radius: height / 2
                        focusItem: root.focusItem // del does the same
                        focused: false
                        opacity: shown ? 1 : 0
                        Accessible.role: Accessible.Button
                        Accessible.name: "Dismiss"
                        onClicked: root.dismissed()

                        Rectangle {
                            anchors.fill: parent
                            radius: close.radius
                            color: close.hovered ? Livery.lineDefault : "transparent"
                        }
                        Icon {
                            anchors.centerIn: parent
                            size: Kit.Spec.iconSmall
                            name: "close"
                        }
                    }
                }
                IconWell {
                    anchors.verticalCenter: parent.verticalCenter
                    size: Spec.count
                    width: Math.max(size, number.implicitWidth + 2 * Spec.countPadding)
                    radius: Livery.radiusControlS
                    visible: root.more > 0

                    Label {
                        id: number
                        anchors.centerIn: parent
                        font.weight: Kit.Spec.partWeight
                        text: root.more
                    }
                }
            }
        }
        Column {
            id: extra
            x: words.x
            y: top.y + top.height + Spec.noteGap
            width: parent.width - x
            spacing: Spec.noteGap
            visible: root.ready || root.actions.length > 0

            Chequer {
                width: parent.width
                height: Kit.Spec.chequerStripHeight
                square: Kit.Spec.chequerStripSquare
                radius: Kit.Spec.sectorRadius
                shown: true
                visible: root.ready
            }
            Row {
                spacing: Kit.Spec.fieldLabelGap
                visible: root.actions.length > 0

                Repeater {
                    model: root.actions

                    Button {
                        required property var modelData
                        size: Livery.sizeHeightDense
                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
    TearOff {
        id: own
        anchors.fill: parent
        radius: root.radius
    }
}

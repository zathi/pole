import QtQuick
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.panels

// One notification, or the newest of a folded app with the edge of the others
// under it.
Control {
    id: root

    property Notification note
    property string when
    property int more: 0 // how many are folded here
    property bool torn: false // on its way out

    readonly property var actions: more > 0 ? [] : note?.actions.filter(a => a.identifier !== "default" && a.identifier !== "inline-reply" && a.text) ?? []
    readonly property bool ready: note?.hints["category"] === "transfer.complete"
    readonly property bool hidden: Privacy.hides("notifications")
    readonly property string title: hidden ? "New notification" : plain(note?.summary ?? "")
    readonly property string body: hidden ? "" : plain(note?.body ?? "")

    signal dismissed

    // words only, whatever the app sent
    function plain(text: string): string {
        return text.replace(/<br\s*\/?>/gi, " ").replace(/<\/?[a-z][^>]*>/gi, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").replace(/\s+/g, " ").trim();
    }

    width: parent?.width ?? 0
    implicitHeight: card.height + (more > 0 ? Spec.stackEdge : 0)
    radius: Livery.radiusControlL
    interactive: !torn
    // the same card may show the next one after it
    onTornChanged: torn ? film.pull() : film.reset()
    Component.onCompleted: if (torn) film.pull()
    Accessible.role: Accessible.ListItem
    Accessible.name: `${note?.appName}: ${title}`

    Rectangle {
        opacity: film.remains
        x: Spec.stackInset
        y: parent.height - height
        width: parent.width - 2 * x
        height: 2 * radius
        radius: root.radius
        color: root.look.bgControl
        visible: root.more > 0
    }
    Rectangle {
        id: card
        opacity: film.remains
        width: parent.width
        height: column.height + 2 * Livery.spaceControls
        radius: root.radius
        color: root.hovered || root.held ? root.surface(root.look.bgGroup) : root.look.bgGroup

        Column {
            id: column
            x: Spec.tilePadding
            y: Livery.spaceControls
            width: parent.width - 2 * x
            spacing: Spec.noteGap

            Label {
                width: parent.width - Livery.sizeHeightKey
                elide: Text.ElideRight
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: root.look.textTertiary
                text: [root.note?.appName, root.when, root.more > 0 ? root.more : ""].filter(t => t).join(" · ")
            }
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
                type: Livery.typeCaptionPointer
                color: root.look.textTertiary
                text: root.body
                visible: text !== ""
            }
            Chequer {
                width: parent.width
                height: Kit.Spec.chequerStripHeight
                square: Kit.Spec.chequerStripSquare
                radius: Kit.Spec.sectorRadius
                shown: true
                visible: root.ready
            }
            Row {
                topPadding: Spec.noteGap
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

        // the point says what it is; under the pointer it is the way to dismiss it
        Item {
            anchors.right: parent.right
            anchors.rightMargin: Livery.spaceIconLabel
            y: Livery.spaceIconLabel
            width: Livery.sizeHeightKey
            height: Livery.sizeHeightKey

            Point {
                anchors.centerIn: parent
                flag: root.note?.urgency === NotificationUrgency.Critical ? root.look.signalCritical
                    : root.ready || root.note?.urgency === NotificationUrgency.Low ? root.look.textPrimary : root.look.signalAsk
                visible: !close.shown
            }
            Control {
                id: close
                readonly property bool shown: root.hovered || hovered
                anchors.fill: parent
                radius: Livery.radiusKey
                focusItem: root.focusItem // del does the same
                focused: false
                opacity: shown ? 1 : 0
                Accessible.role: Accessible.Button
                Accessible.name: "Dismiss"
                onClicked: root.dismissed()

                Rectangle {
                    anchors.fill: parent
                    radius: close.radius
                    color: close.hovered ? root.look.lineDefault : "transparent"
                }
                Icon {
                    anchors.centerIn: parent
                    size: Kit.Spec.iconSmall
                    name: "close"
                }
            }
        }
    }

    TearOff {
        id: film
        anchors.fill: card
        radius: root.radius
    }
}

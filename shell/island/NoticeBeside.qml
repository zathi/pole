import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.island

// A moment beside the island, in one line, while the island is kept clean. It keeps
// what it says while it leaves.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)
    property var moment
    property var kept: null
    onMomentChanged: if (moment) kept = moment
    Component.onCompleted: if (moment) kept = moment

    readonly property string kind: kept?.kind ?? ""
    readonly property bool note: kind === "notification"
    readonly property string title: !note ? "" : Privacy.hides("notifications") ? "new notification"
        : Notes.plain(kept.what?.summary || kept.what?.body || "")

    implicitWidth: note ? words.width + 2 * Spec.glancePadding
        : kind === "level" ? Spec.besideLevel : kind === "charging" ? Spec.newsWidth
        : kind === "break" ? Spec.breakWidth : Spec.glanceWidth

    Row {
        id: words
        x: Spec.glancePadding
        height: parent.height
        spacing: Spec.satelliteGap
        visible: root.note

        Point {
            id: point
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.notePoint
            implicitHeight: Spec.notePoint
            flag: Notes.critical(root.kept) ? root.look.signalCritical : root.look.signalAsk
        }
        Mono {
            id: from
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.satelliteTitle / 2)
            elide: Text.ElideRight
            text: root.note ? root.kept.what?.appName ?? "" : ""
            visible: text !== ""
        }
        Words {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.besideNote - 2 * Spec.glancePadding - point.width - Spec.satelliteGap
                - (from.visible ? from.width + Spec.satelliteGap : 0))
            type: Livery.typeCaptionPointer
            elide: Text.ElideRight
            text: root.title
        }
    }
    Loader {
        anchors.fill: parent
        active: root.kind !== "" && !root.note
        sourceComponent: root.kind === "level" ? level : news
    }
    Component { id: level; LevelView { what: root.kept?.what ?? "volume" } }
    Component { id: news; NewsView { kind: root.kind; what: root.kept?.what ?? null } }
}

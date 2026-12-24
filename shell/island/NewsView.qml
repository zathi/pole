import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.island

// One line of news: a point, the words, and what belongs at the end of it.
Item {
    id: root

    property string kind // critical, finished, charging, break
    property var what: ({})

    Row {
        id: start
        x: Spec.glancePadding
        height: parent.height
        spacing: Spec.glanceGap

        Heartbeat {
            anchors.verticalCenter: parent.verticalCenter
            flag: root.kind === "critical" ? Livery.signalCritical : Livery.textPrimary
            visible: root.kind === "critical" || root.kind === "break"
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: Livery.signalOk
            visible: root.kind === "finished"
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "charging"
            color: Livery.textPrimary
            visible: root.kind === "charging"
        }
        Words {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, end.x - Spec.glanceGap - x - start.x)
            type: Livery.typeCaptionPointer
            font.weight: Spec.clockWeight
            elide: Text.ElideMiddle
            text: root.kind === "break" ? "Break reminder" : root.what?.text ?? ""
            visible: text !== ""
        }
    }
    Sectors {
        x: start.x + start.width + Spec.glanceGap
        width: end.x - Spec.glanceGap - x
        height: Spec.levelHeight
        anchors.verticalCenter: parent.verticalCenter
        value: (root.what?.percent ?? 0) / 100
        lit: Livery.textPrimary
        unlit: Livery.lineDefault
        visible: root.kind === "charging"
    }
    Item {
        id: end
        x: root.width - width - (root.kind === "break" ? (root.height - later.height) / 2 : Spec.glancePadding)
        width: root.kind === "finished" ? chequer.width : root.kind === "break" ? later.width : value.width
        height: parent.height

        Mono {
            id: value
            anchors.verticalCenter: parent.verticalCenter
            color: root.kind === "charging" ? Livery.textPrimary : Livery.textTertiary
            text: root.kind === "charging" ? `${root.what?.percent ?? 0}%` : root.what?.value ?? ""
            visible: root.kind === "critical" || root.kind === "charging"
        }
        Chequer {
            id: chequer
            anchors.verticalCenter: parent.verticalCenter
            height: Spec.finishedHeight
            square: height / 2
            radius: 0
            visible: root.kind === "finished"
        }
        Button {
            id: later
            anchors.verticalCenter: parent.verticalCenter
            size: Livery.sizeHeightDense
            text: "Later"
            visible: root.kind === "break"
            onClicked: News.later()
        }
    }
}

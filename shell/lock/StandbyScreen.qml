import QtQuick
import qs
import qs.kit
import qs.services
import qs.lock

// Idle, not locked: true black, the time in smoke, how many notifications wait
// and one dim line for the music. All of it drifts, so nothing burns in.
Rectangle {
    id: root

    readonly property color smoke: Dark.textTertiary
    readonly property real k: Math.min(width, height) / Spec.height

    // a slow walk around the centre, one step a minute
    function drift(minute: int): real {
        const steps = Spec.driftMax / Spec.drift;
        const at = minute % (4 * steps);
        return Spec.drift * (at <= steps ? at : at <= 3 * steps ? 2 * steps - at : at - 4 * steps);
    }

    color: Dark.bgFloat

    MouseArea { // the click that wakes it goes nowhere else
        anchors.fill: parent
        cursorShape: Qt.BlankCursor
    }

    Item {
        x: root.drift(Now.minute)
        y: root.drift(Now.minute + Spec.driftMax / Spec.drift)
        width: parent.width
        height: parent.height

        Column {
            anchors.centerIn: parent
            spacing: Spec.formGap

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeDisplayLPointer
                // the space after the last letter does not count
                anchors.horizontalCenterOffset: font.letterSpacing / 2
                readonly property real size: Spec.dimClock * root.k
                font.pixelSize: size
                font.letterSpacing: Livery.typeDisplayLPointer.tracking * size
                lineHeight: Math.round(Livery.typeDisplayLPointer.lineHeight * size)
                renderType: Text.CurveRendering
                color: root.smoke
                text: Now.time
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeLabelPointer
                color: root.smoke
                text: Now.shortDay + (Options.count && Now.waiting > 0 ? ` · ${Now.waiting} waiting` : "")
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Spec.trackBottom
            spacing: Livery.spaceIconLabel
            visible: Options.media && Players.playing

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Dark.textDisabled
            }
            Label {
                color: root.smoke
                text: [Players.title, Players.artist].filter(t => t !== "").join(" — ")
            }
        }
    }
}

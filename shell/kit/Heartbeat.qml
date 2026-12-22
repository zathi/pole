import QtQuick
import qs

// Live: recording, listening. A double beat once a second, the only thing that
// moves on its own.
Item {
    id: root

    property bool beating: true
    property color flag: Livery.signalCritical

    implicitWidth: Spec.heart
    implicitHeight: Spec.heart

    Rectangle {
        anchors.centerIn: parent
        width: root.width + 2 * Spec.heartHalo
        height: width
        radius: width / 2
        color: Qt.alpha(root.flag, Spec.heartHaloOpacity)
    }

    Rectangle {
        id: core
        anchors.fill: parent
        radius: height / 2
        color: root.flag
    }

    component Beat: ParallelAnimation {
        id: beat

        property real size: 1
        property real light: 1
        property int duration: Spec.beatRise

        NumberAnimation { target: core; property: "scale"; to: beat.size; duration: beat.duration }
        NumberAnimation { target: core; property: "opacity"; to: beat.light; duration: beat.duration }
    }

    SequentialAnimation {
        running: root.beating && root.visible && !Motion.reduced
        loops: Animation.Infinite
        onStopped: {
            core.scale = 1;
            core.opacity = 1;
        }

        Beat { size: Spec.beatLub }
        Beat { duration: Spec.beatFall }
        Beat { size: Spec.beatDub }
        Beat { light: Spec.beatDim }
        PauseAnimation { duration: Spec.beatRest }
    }
}

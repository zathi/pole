import QtQuick
import Quickshell
import qs
import qs.kit
import qs.center

// One piece of the panel, where its layout puts it. It rises into place, a little
// after the ones before it, and a click on it stays on it.
FocusScope {
    id: root

    property var place // of Spec.layouts, or undefined where the layout has none
    property real grown: 0
    default property alias content: face.data

    x: place?.[0] ?? 0
    y: (place?.[1] ?? 0) + Spec.rise * (1 - grown)
    width: place?.[2] ?? 0
    height: place?.[3] ?? 0
    visible: place !== undefined
    opacity: grown
    scale: Spec.from + (1 - Spec.from) * grown

    function rise(): void {
        rising.restart();
    }
    onVisibleChanged: if (visible) rise()
    Component.onCompleted: if (visible) rise()

    SequentialAnimation {
        id: rising
        PropertyAction { target: root; property: "grown"; value: 0 }
        PauseAnimation { duration: Motion.ms((root.place?.[4] ?? 0) * Spec.stagger) }
        Morph { target: root; property: "grown"; to: 1; duration: Motion.ms(Spec.opening) }
    }

    MouseArea { anchors.fill: parent }
    Elevation {
        anchors.fill: parent
        elevation: Spec.elevation(Livery.theme === "light")
        radius: Livery.radiusCard
    }
    Rectangle {
        id: face
        anchors.fill: parent
        radius: Livery.radiusCard
        color: Livery.bgGroup
    }
}

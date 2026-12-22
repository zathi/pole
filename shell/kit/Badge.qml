import QtQuick
import qs

// A count: chalk when it waits for you, carbon when it only counts. fresh is the
// blue point alone: new, with no number. Nothing at zero.
Item {
    id: root

    property int count: 0
    property bool waiting: false
    property bool fresh: false
    property bool cut: false // on top of something
    property color ground: Livery.bgPanel

    implicitWidth: fresh ? Spec.presence : Math.max(Spec.badge, label.implicitWidth + 2 * Spec.badgePadding)
    implicitHeight: fresh ? Spec.presence : Spec.badge
    visible: fresh || count > 0

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Spec.cutout
        radius: height / 2
        color: root.ground
        visible: root.cut
    }
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.fresh ? Livery.signalAsk : root.waiting ? Livery.bgInverse : Livery.bgControl
    }
    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.labelSmall
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        color: root.waiting ? Livery.textInverse : Livery.textSecondary
        text: root.waiting && root.count > Spec.badgeMax ? Spec.badgeMax + "+" : root.count
        visible: !root.fresh
    }
}

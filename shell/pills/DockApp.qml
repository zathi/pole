import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.pills

// One app of the dock. It grows a little under the pointer, and its neighbours
// a little less.
Item {
    id: root

    property var app
    property string output
    property int icon: Spec.icon
    property var ink: Livery
    property int near: -1 // how far the pointed app is; -1 when there is none

    signal pointed(bool on)

    width: icon + Spec.iconRoom
    height: Spec.cell

    // the dock grows first, then shows what is new
    SequentialAnimation on opacity {
        PropertyAction { value: 0 }
        PauseAnimation { duration: Motion.delay }
        NumberAnimation { to: 1; duration: Motion.fade }
    }

    AppIcon {
        anchors.centerIn: parent
        source: Quickshell.iconPath(root.app?.entry?.icon ?? root.app?.key ?? "", true)
        size: Motion.reduced || root.near < 0 || root.near > 1 ? root.icon
            : root.icon + (root.near === 0 ? Spec.iconPointed : Spec.iconBeside)

        Behavior on size { Morph {} }
    }
    Mark {
        ink: root.ink
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height + Spec.tickBelow - height
        focused: root.app?.focused ?? false
        visible: (root.app?.windows.length ?? 0) > 0
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: {
            wait.passed = false;
            root.pointed(containsMouse);
            if (containsMouse)
                Previews.point(root.app?.key ?? "", root.output, root.mapToItem(null, root.width / 2, 0).x);
            else
                Previews.unpoint(root.app?.key ?? "");
        }
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            Modality.keys = false;
            Previews.close();
            if (event.button === Qt.RightButton)
                Over.askApp(root.app?.key ?? "", root.output, root.mapToItem(null, root.width / 2, 0).x);
            else
                Apps.press(root.app?.key ?? "");
        }
    }

    // its name, as the app writes it
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: -height - Livery.spaceChip - Math.ceil((Spec.dockHeight - Spec.cell) / 2) // clear of the dock
        width: name.implicitWidth + 2 * Kit.Spec.tagPaddingX
        height: name.implicitHeight + 2 * Kit.Spec.tagPaddingY
        radius: Livery.radiusKey
        color: root.ink.bgControl // flat: it is too low for the light of a tile
        opacity: wait.passed && Previews.key !== root.app?.key ? 1 : 0
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: Motion.fade } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -Spec.hairline
            radius: parent.radius + Spec.hairline
            color: "transparent"
            border.width: Spec.hairline
            border.color: root.ink.lineHairline
        }
        SmallLabel {
            id: name
            anchors.centerIn: parent
            font.pixelSize: Spec.nameText
            color: root.ink.textPrimary
            text: root.app?.name ?? ""
        }
    }
    Timer {
        id: wait
        property bool passed: false
        interval: Spec.nameDelay
        running: area.containsMouse
        onTriggered: passed = true
    }
}

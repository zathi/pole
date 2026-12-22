import QtQuick
import Quickshell.Services.SystemTray
import qs.kit
import qs.services
import qs.pills

// A background app on the pill.
Item {
    id: root

    property SystemTrayItem item
    property string output
    readonly property string state_: item ? Tray.state(item) : "passive"

    implicitWidth: Spec.paddockIcon
    implicitHeight: Spec.paddockIcon

    AppIcon {
        anchors.fill: parent
        size: Spec.paddockIcon
        source: root.item?.icon ?? ""
    }
    Mark {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height + Spec.paddockTickBelow - height
        asks: root.state_ === "attention"
        visible: root.state_ !== "passive"
    }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -Spec.paddockGap / 2
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            Modality.keys = false;
            if (event.button === Qt.MiddleButton)
                root.item.secondaryActivate();
            else if (event.button === Qt.RightButton || root.item.onlyMenu)
                Over.ask(root.item, root.output, root.mapToItem(null, root.width, 0).x);
            else
                root.item.activate();
        }
        onWheel: event => root.item.scroll(event.angleDelta.y, false)
    }
}

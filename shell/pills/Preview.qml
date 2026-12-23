import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.services
import qs.pills

// One window, live, with its title. Its app's icon stands in until the first
// picture arrives, or for good where a window cannot be streamed.
Control {
    id: root

    required property int win
    property string icon
    property real pictureWidth
    property real pictureHeight

    implicitWidth: pictureWidth + 2 * Livery.spaceChip
    implicitHeight: column.height + 2 * Livery.spaceChip
    radius: Livery.radiusControl
    Accessible.role: Accessible.Button
    Accessible.name: title.text
    onClicked: {
        Niri.focusWindow(win);
        Previews.close();
    }

    // nothing to open when nothing can draw it
    LazyLoader {
        id: stream
        active: live.status === Loader.Ready

        Stream { target: "window " + root.win }
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.surface("transparent")
    }
    Column {
        id: column
        x: Livery.spaceChip
        y: Livery.spaceChip
        width: root.pictureWidth
        spacing: Livery.spaceChip

        Label {
            id: title
            width: parent.width
            type: Livery.typeCaptionPointer
            color: root.hovered ? Livery.textPrimary : Livery.textSecondary
            elide: Text.ElideRight
            text: Niri.windows[root.win]?.title ?? ""
        }
        ClippingRectangle {
            width: root.pictureWidth
            height: root.pictureHeight
            radius: Livery.radiusControlS
            color: Livery.bgGroup

            AppIcon {
                anchors.centerIn: parent
                source: root.icon
                visible: !live.item?.ready
            }
            Loader {
                id: live
                anchors.centerIn: parent
                source: "Live.qml"
                // the whole window, never stretched
                readonly property size full: item?.streamSize ?? Qt.size(0, 0)
                readonly property real fit: full.width > 0
                    ? Math.min(parent.width / full.width, parent.height / full.height) : 0
                width: full.width * fit
                height: full.height * fit
                onLoaded: item.nodeId = Qt.binding(() => stream.item?.node ?? 0)
            }
        }
    }
}

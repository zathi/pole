import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.dialogs

// A screen or a window you may share, live, with its name. The glyph or the
// app's icon stands in until the first picture arrives.
Control {
    id: root

    property string target // "screen DP-3" or "window 12"
    property bool live: true
    property bool selected: false
    property bool ringedInside: false // it has the keyboard
    property real tall
    property string icon
    property string glyph
    property string title
    property string detail

    implicitHeight: words.y + words.height
    radius: Spec.pictureRadius
    Accessible.role: Accessible.RadioButton
    Accessible.name: `${title}, ${detail}`
    Accessible.checked: selected

    LazyLoader {
        id: stream
        active: root.live && picture.status === Loader.Ready

        Stream { target: root.target }
    }
    ClippingRectangle {
        id: frame
        width: parent.width
        height: root.tall
        radius: Spec.pictureRadius
        color: root.surface(Livery.bgGroup)

        Image {
            id: own
            anchors.centerIn: parent
            width: Spec.pictureIcon
            height: Spec.pictureIcon
            sourceSize: Qt.size(2 * width, 2 * height)
            source: root.icon === "" ? "" : Quickshell.iconPath(root.icon, true)
            visible: status === Image.Ready && !picture.item?.ready
        }
        Icon {
            anchors.centerIn: parent
            name: root.glyph
            size: Spec.pictureGlyph
            color: Livery.textTertiary
            visible: own.status !== Image.Ready && !picture.item?.ready
        }
        Loader {
            id: picture
            anchors.centerIn: parent
            source: "Live.qml"
            // the whole of it, never stretched
            readonly property size full: item?.streamSize ?? Qt.size(0, 0)
            readonly property real fit: full.width > 0
                ? Math.min(parent.width / full.width, parent.height / full.height) : 0
            width: full.width * fit
            height: full.height * fit
            onLoaded: item.nodeId = Qt.binding(() => stream.item?.node ?? 0)
        }
    }
    Rectangle {
        anchors.fill: frame
        radius: frame.radius
        color: "transparent"
        border.width: Spec.pictureLine
        border.color: Livery.signalSelect
        visible: root.selected
    }
    Item {
        anchors.fill: frame

        FocusRing {
            on: root.ringedInside
            around: frame.radius
        }
    }
    Column {
        id: words
        y: root.tall + Livery.spaceChip
        width: parent.width

        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeBodyPointer
            color: root.selected ? Livery.textPrimary : Livery.textBody
            text: root.title
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textTertiary
            text: root.detail
        }
    }
}

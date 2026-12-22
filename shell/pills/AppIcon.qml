import QtQuick
import Quickshell
import qs
import qs.kit
import qs.pills

// An app's own picture, or livery's window when it has none.
Item {
    id: root

    property string source
    property real size: Spec.icon
    // a name the icon theme does not have would come out as a purple square
    readonly property string themed: source.startsWith("image://icon/") && !source.includes("?")
        ? source.slice("image://icon/".length) : ""
    readonly property bool missing: source === "" || (themed !== "" && !Quickshell.hasThemeIcon(themed))

    implicitWidth: size
    implicitHeight: size

    Image {
        id: picture
        anchors.fill: parent
        source: root.missing ? "" : root.source
        sourceSize: Qt.size(Spec.iconSource, Spec.iconSource)
        fillMode: Image.PreserveAspectFit
        mipmap: true
        visible: status === Image.Ready
    }
    Icon {
        anchors.centerIn: parent
        name: "window"
        size: root.size
        color: Look.of(QsWindow.window).textSecondary
        visible: root.missing || picture.status === Image.Error
    }
}

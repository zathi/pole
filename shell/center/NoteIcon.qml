import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.center

// The app of a notification, on a square of its own. An app without an icon gets
// livery's bell, and what Pole itself says the glyph it is given.
Rectangle {
    id: root

    property Notification note
    property string glyph: "notifications"
    property color ink: Livery.textPrimary
    readonly property string source: {
        if (!note)
            return "";
        const own = note.appIcon, entry = DesktopEntries.heuristicLookup(note.desktopEntry || note.appName);
        if (own.startsWith("/") || own.includes("://"))
            return own.startsWith("/") ? "file://" + own : own;
        return (own && Quickshell.iconPath(own, true)) || (entry?.icon && Quickshell.iconPath(entry.icon, true)) || "";
    }

    property real size: Spec.noteIcon

    implicitWidth: size
    implicitHeight: size
    radius: Livery.radiusControl
    color: Livery.bgHover

    Image {
        id: image
        anchors.centerIn: parent
        width: Spec.noteImage
        height: Spec.noteImage
        source: root.source
        sourceSize: Qt.size(2 * width, 2 * height)
        asynchronous: true
    }
    Icon {
        anchors.centerIn: parent
        name: root.glyph
        size: Spec.noteGlyph
        color: root.ink
        visible: root.source === "" || image.status === Image.Error
    }
}

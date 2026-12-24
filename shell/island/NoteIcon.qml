import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.config
import qs.island

// The app of a notification, on a square of its own. An app without an icon gets the glyph
// of what it says, and what Pole itself says the glyph it is given. The point is a flag.
IconWell {
    id: root

    property Notification note
    property string glyph: Notes.glyph(note)
    property color flag: "transparent" // none
    property color ground: Livery.theme === "light" ? Livery.bgPanel : Livery.theme === "high-contrast" ? Livery.bgGroup : Livery.bgControl
    readonly property bool faced: source !== "" && image.status !== Image.Error
    readonly property string source: {
        if (!note || Privacy.hides("notifications"))
            return "";
        const own = note.appIcon, entry = DesktopEntries.heuristicLookup(note.desktopEntry || note.appName);
        if (own.startsWith("/") || own.includes("://"))
            return own.startsWith("/") ? "file://" + own : own;
        return (own && Quickshell.iconPath(own, true)) || (entry?.icon && Quickshell.iconPath(entry.icon, true)) || "";
    }

    size: Spec.noteIcon
    radius: Livery.radiusControlL
    icon: faced ? "" : glyph

    Image {
        id: image
        anchors.centerIn: parent
        width: Spec.noteImage
        height: Spec.noteImage
        source: root.source
        sourceSize: Qt.size(2 * width, 2 * height)
        asynchronous: true
    }
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: -Spec.notePointOut
        width: Spec.notePoint
        height: width
        radius: width / 2
        color: root.ground
        visible: root.flag.a > 0

        Rectangle {
            anchors.fill: parent
            anchors.margins: Spec.notePointCut
            radius: width / 2
            color: root.flag
        }
    }
}

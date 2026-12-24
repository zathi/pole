import QtQuick
import Quickshell
import qs

// What an icon stands on: a circle, or a square with a radius. On, it is chalk. An app's own
// icon goes inside it, in place of the glyph.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string icon // a glyph, or none
    property real size: Spec.well
    property real iconSize: Spec.wellIcon
    property bool on: false
    property color ink: !enabled ? look.textDisabled : on ? look.textInverse : look.textPrimary

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: on ? look.bgInverse : look === Livery && Livery.theme === "light" ? look.bgControl
        : Livery.theme === "high-contrast" ? look.bgHover : look.lineDefault // there the line is as light as a glyph that is off

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.ink
        visible: root.icon !== ""
    }
}

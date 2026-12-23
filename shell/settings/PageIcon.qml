import QtQuick
import QtQuick.Shapes
import Quickshell
import qs
import qs.kit as Kit
import qs.settings

// An icon of the settings: livery's, or one of the six drawn for the pages and the
// grip, which wait here until the kit has them.
Item {
    id: root

    readonly property var look: Kit.Look.of(QsWindow.window)
    property string name
    property color color: look.textPrimary
    property real size: Spec.menuIcon

    readonly property string screen: "M4.5 3.5h11a2 2 0 0 1 2 2v9a2 2 0 0 1 -2 2h-11a2 2 0 0 1 -2 -2v-9a2 2 0 0 1 2 -2z"
    readonly property var ours: ({
        appearance: ["M3 10a7 7 0 1 0 14 0a7 7 0 1 0 -14 0z", "M10 5.6a4.4 4.4 0 0 1 0 8.8z"],
        island: [screen, "M8 6h4a1.1 1.1 0 0 1 0 2.2h-4a1.1 1.1 0 0 1 0-2.2z"],
        shelf: [screen, "M5.6 12.1h.6a0.9 0.9 0 0 1 0 1.8h-.6a0.9 0.9 0 0 1 0-1.8zM9.1 12.1h1.8a0.9 0.9 0 0 1 0 1.8h-1.8a0.9 0.9 0 0 1 0-1.8zM13.8 12.1h.6a0.9 0.9 0 0 1 0 1.8h-.6a0.9 0.9 0 0 1 0-1.8z"],
        wallpaper: ["M4.5 3.5h11a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-11a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2zM7 17h6M10 13.5V17M2.5 11l4-3.5 3.5 3 2.5-2 5 4", ""],
        windows: ["M4.5 4h5a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-5a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2zM17.5 4h-1.5a1.5 1.5 0 0 0 -1.5 1.5v9a1.5 1.5 0 0 0 1.5 1.5h1.5", ""],
        keyboard: ["M4.5 5h11a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-11a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2zM5.8 8.3h.01M8.6 8.3h.01M11.4 8.3h.01M14.2 8.3h.01M7 11.8h6", ""],
        grip: ["M7.5 5h.01M12.5 5h.01M7.5 10h.01M12.5 10h.01M7.5 15h.01M12.5 15h.01", ""]
    })
    readonly property var glyph: ours[name] ?? Kit.Glyphs.paths[name] ?? ["", ""]

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: Kit.Spec.glyphGrid
        height: Kit.Spec.glyphGrid
        scale: root.size / Kit.Spec.glyphGrid
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.name === "grip" ? Kit.Spec.glyphLine : Kit.Spec.glyphLineSmall
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.glyph[0] }
        }
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillColor: root.color
            PathSvg { path: root.glyph[1] }
        }
    }
}

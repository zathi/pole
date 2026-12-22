import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The island on this screen, with its open size dashed around it. Try plays the
// real thing on the real island too; nothing stays behind.
Hero {
    id: root

    readonly property bool hangs: Config.now.islandShape === "notch"
        || Config.now.islandShape === "auto" && (Shared.hanging[QsWindow.window?.screen?.name ?? ""] ?? false)

    caption: `${sketch.open ? "open" : "at rest"} · ${hangs ? "hanging" : "floating"}`
    buttons: [
        Button {
            text: "try a notification"
            enabled: Notifications.available && !sketch.open
            onClicked: { note.running = true; back.restart(); }
        },
        Button {
            text: "try the full island"
            onClicked: Shared.show("island", "space")
        }
    ]

    // the same way any app sends one; transient, so it asks not to be kept
    Process {
        id: note
        command: ["busctl", "--user", "call", "--", "org.freedesktop.Notifications", "/org/freedesktop/Notifications",
            "org.freedesktop.Notifications", "Notify", "susssasa{sv}i", "pole", "0", "", "this is how a notification arrives", "",
            "0", "1", "transient", "b", "true", "-1"]
    }
    Timer {
        id: back
        interval: Config.now.closeAfter * 1000
    }

    Image {
        anchors.fill: parent
        source: Shared.wallpaper === "" ? "" : "file://" + Shared.wallpaper.split("/").map(encodeURIComponent).join("/")
        sourceSize.width: width * Screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        verticalAlignment: Image.AlignTop
        autoTransform: true
        asynchronous: true
    }

    Shape {
        id: next
        anchors.horizontalCenter: parent.horizontalCenter
        y: sketch.y
        width: Spec.openWidth
        height: Spec.openHeight
        visible: !sketch.open
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Dark.textSecondary
            strokeWidth: Spec.line
            strokeStyle: ShapePath.DashLine
            dashPattern: [Spec.dash, Spec.dash]
            fillColor: "transparent"
            PathRectangle {
                width: next.width
                height: next.height
                topLeftRadius: Spec.openRadius * (1 - sketch.hang)
                topRightRadius: topLeftRadius
                bottomLeftRadius: Spec.openRadius
                bottomRightRadius: Spec.openRadius
            }
        }
    }

    Sketch {
        id: sketch
        anchors.horizontalCenter: parent.horizontalCenter
        hangs: root.hangs
        open: back.running

        Label {
            anchors.centerIn: parent
            width: Math.min(implicitWidth, Spec.openWidth - 2 * Spec.openPadding)
            type: Livery.typeTitlePointer
            color: Dark.textPrimary
            text: "this is how a notification arrives"
            opacity: sketch.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: sketch.open ? Motion.fade : Motion.delay } }
        }
    }
}

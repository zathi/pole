import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// The frame around what is captured, and what a picture or a recording will be.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property bool films: Draft.touched.startsWith("record")
    readonly property bool pointer: films ? view.recordPointer : view.shotPointer
    readonly property string folder: Pages.say(films ? "recordFolder" : "shotFolder", films ? view.recordFolder : view.shotFolder)

    pictured: true
    caption: films ? [`${folder}/recording.mp4`, `${view.recordFps} fps`, Pages.say("recordQuality", view.recordQuality),
            view.recordSound ? "sound" : "", view.recordMic ? "microphone" : ""].filter(t => t !== "").join(" · ")
        : [`${folder}/screenshot.${view.shotFormat}`, view.shotCopies ? "and on the clipboard" : ""].filter(t => t !== "").join(" · ")
    buttons: [
        Button { text: "screenshots"; kind: root.films ? "ghost" : "secondary"; visible: root.films; onClicked: Draft.show("shotFolder", "") },
        Button { text: "recordings"; kind: "ghost"; visible: !root.films; onClicked: Draft.show("recordFolder", "") }
    ]

    Backdrop {}

    front: Item {
        id: frame
        x: root.width * (1 - Spec.framePart) / 2
        y: Spec.heroPadding + Spec.gap / 2
        width: root.width * Spec.framePart
        height: root.height - y - Spec.gap - 2 * Spec.heroBottom - Livery.sizeHeightDefault

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: Spec.line
            border.color: Dark.textPrimary
        }
        Repeater {
            model: 4

            Point {
                required property int index
                x: (index % 2) * frame.width - width / 2
                y: Math.floor(index / 2) * frame.height - height / 2
                implicitWidth: Launcher.Spec.shotPoint
                implicitHeight: Launcher.Spec.shotPoint
                flag: root.films ? Dark.signalCritical : Dark.textPrimary
            }
        }
        // a pointer, as the picture would have it
        Shape {
            x: parent.width / 2
            y: parent.height / 2
            width: Spec.arrow
            height: Spec.arrow
            opacity: root.pointer ? root.rest : 0
            visible: opacity > 0
            preferredRendererType: Shape.CurveRenderer
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }

            ShapePath {
                fillColor: Dark.textPrimary
                strokeColor: Dark.bgFloat
                strokeWidth: Spec.line
                PathSvg { path: "M1 1v18l5-4.5 3 7 3-1.3-3-6.7h7z" }
            }
        }
    }
}

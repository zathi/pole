import QtQuick
import Quickshell
import qs

// Done. play() shows it once, for two seconds.
Canvas {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property bool shown: false
    property real radius: Spec.chequerRadius
    property int square: Spec.chequerSquare
    readonly property color light: root.look.bgInverse
    readonly property color dark: root.look.textInverse

    function play(): void {
        shown = true;
        hold.restart();
    }

    implicitWidth: Spec.chequer
    implicitHeight: Spec.chequer
    visible: shown

    onLightChanged: requestPaint()
    onDarkChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        const side = square;
        ctx.reset();
        ctx.beginPath();
        ctx.roundedRect(0, 0, width, height, radius, radius);
        ctx.clip();
        ctx.fillStyle = light;
        ctx.fillRect(0, 0, width, height);
        ctx.fillStyle = dark;
        for (let y = 0; y * side < height; y++)
            for (let x = (y + 1) % 2; x * side < width; x += 2)
                ctx.fillRect(x * side, y * side, side, side);
    }

    Timer {
        id: hold
        interval: Spec.chequerHold
        onTriggered: root.shown = false
    }
}

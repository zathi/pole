import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings
import "Screens.js" as Screens

// The screens to scale. Drag one, or move it with the arrows: the edge it would
// share lights up.
Hero {
    id: root

    readonly property var screens: NiriFile.screens
    // the drawing holds still while a screen is dragged
    property var frame: ({ x: 0, y: 0, k: 0 })
    property string dragged: ""
    property var ghost: null // where the dragged one would land
    readonly property bool narrow: width < Spec.sampleRoom // no room beside the name: over it

    function fit(): void {
        if (dragged !== "" || screens.length === 0 || area.width <= 0)
            return;
        const [x, y] = ["x", "y"].map(a => Math.min(...screens.map(s => s[a])));
        const w = Math.max(...screens.map(s => s.x + s.w)) - x;
        const h = Math.max(...screens.map(s => s.y + s.h)) - y;
        const k = Math.min(area.width / w, area.height / h) * Spec.screensPart;
        frame = { k, x: (area.width - w * k) / 2 - x * k, y: (area.height - h * k) / 2 - y * k };
    }
    function boxes(name: string): var {
        return screens.filter(s => s.name !== name);
    }
    // to that side of every other screen
    function push(screen: var, dx: int, dy: int): void {
        const others = boxes(screen.name);
        const far = Object.assign({}, screen, {
            x: dx < 0 ? Math.min(...others.map(s => s.x)) - screen.w : dx > 0 ? Math.max(...others.map(s => s.x + s.w)) : others[0].x,
            y: dy < 0 ? Math.min(...others.map(s => s.y)) - screen.h : dy > 0 ? Math.max(...others.map(s => s.y + s.h)) : others[0].y
        });
        NiriFile.moveScreen(screen.name, far.x, far.y);
    }

    onScreensChanged: fit()
    title: "displays"
    aside: "pole does not change niri's config"
    caption: screens.length === 0 ? NiriFile.outputsWhy
        : screens.length === 1 ? "1 screen" : `${screens.length} screens · drag one to where it stands`

    Canvas {
        id: grid
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.fillStyle = Dark.lineDefault;
            for (let x = Spec.gridStep; x < width; x += Spec.gridStep)
                for (let y = Spec.gridStep; y < height; y += Spec.gridStep)
                    c.fillRect(x, y, Spec.gridDot, Spec.gridDot);
        }
    }

    Item {
        id: area
        anchors.right: parent.right
        width: root.narrow ? parent.width : parent.width * Spec.screensWide
        height: Spec.hero - (root.narrow ? root.rise + root.fitted : Livery.sizeHeightDefault + Spec.heroBottom)
        opacity: root.rest
        visible: opacity > 0
        onWidthChanged: root.fit()
        onHeightChanged: root.fit()

        Repeater {
            model: ScriptModel { values: root.screens.map(s => s.name) }

            Rectangle {
                id: box

                required property string modelData
                readonly property var screen: root.screens.find(s => s.name === modelData) ?? null
                readonly property bool moves: root.screens.length > 1
                readonly property bool ringed: activeFocus && Modality.keys

                property point pull // how far the pointer has taken it

                x: root.frame.x + (screen?.x ?? 0) * root.frame.k + pull.x
                y: root.frame.y + (screen?.y ?? 0) * root.frame.k + pull.y
                z: hand.pressed ? 1 : 0
                width: (screen?.w ?? 0) * root.frame.k
                height: (screen?.h ?? 0) * root.frame.k
                radius: Livery.radiusControl
                color: hand.pressed || hand.containsMouse && moves ? Dark.bgHover : Dark.bgControl
                border.width: Spec.line
                border.color: Dark.lineDefault
                activeFocusOnTab: moves
                Accessible.role: Accessible.Button
                Accessible.name: screen?.label ?? ""

                Behavior on x { enabled: !hand.pressed; Morph {} }
                Behavior on y { enabled: !hand.pressed; Morph {} }

                Keys.onPressed: event => {
                    Modality.keys = true;
                    const by = { [Qt.Key_Left]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_Down]: [0, 1] }[event.key];
                    if (!by)
                        return;
                    root.push(screen, by[0], by[1]);
                    event.accepted = true;
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 2 * Livery.spaceIconLabel

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        type: Livery.typeTitlePointer
                        color: Dark.textPrimary
                        text: box.modelData
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        type: Livery.typeLabelPointer
                        font.letterSpacing: 0
                        color: Dark.textSecondary
                        text: box.screen ? box.screen.mode.replace("x", "×") : ""
                    }
                }
                FocusRing {
                    on: box.ringed
                    around: box.radius
                }
                MouseArea {
                    id: hand

                    property point from

                    function place(): var {
                        const at = Object.assign({}, box.screen, {
                            x: Math.round((box.x - root.frame.x) / root.frame.k),
                            y: Math.round((box.y - root.frame.y) / root.frame.k)
                        });
                        return Object.assign(at, Screens.snap(at, root.boxes(box.modelData), Spec.magnet / root.frame.k, Spec.shareLeast));
                    }

                    anchors.fill: parent
                    enabled: box.moves
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: event => {
                        Modality.keys = false;
                        box.forceActiveFocus(Qt.MouseFocusReason);
                        from = Qt.point(event.x, event.y);
                        root.dragged = box.modelData;
                    }
                    onPositionChanged: event => {
                        if (!pressed)
                            return;
                        box.pull = Qt.point(box.pull.x + event.x - from.x, box.pull.y + event.y - from.y);
                        root.ghost = place();
                    }
                    onReleased: {
                        const to = root.ghost;
                        root.dragged = "";
                        root.ghost = null;
                        box.pull = Qt.point(0, 0);
                        if (to)
                            NiriFile.moveScreen(box.modelData, to.x, to.y);
                        root.fit();
                    }
                    onCanceled: {
                        box.pull = Qt.point(0, 0);
                        root.dragged = "";
                        root.ghost = null;
                    }
                }
            }
        }

        // the edge they would share
        Rectangle {
            readonly property var edge: root.ghost ? Screens.shared(root.ghost, root.boxes(root.ghost.name)) : null
            x: root.frame.x + (edge?.x ?? 0) * root.frame.k - Spec.edgeLight / 2
            y: root.frame.y + (edge?.y ?? 0) * root.frame.k - Spec.edgeLight / 2
            z: 2
            width: (edge?.w ?? 0) * root.frame.k + Spec.edgeLight
            height: (edge?.h ?? 0) * root.frame.k + Spec.edgeLight
            radius: Spec.edgeLight / 2
            color: Dark.textPrimary
            visible: edge !== null
        }
    }
}

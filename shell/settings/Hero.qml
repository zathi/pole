import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.settings

// The preview of a page: what its settings do, drawn, or what it is about right now,
// very large; and a foot that says it in words, with the page's buttons. Changes wait
// there to be saved. It takes whatever size it is given, so that it stands on top of
// the settings or beside them, where it is upright.
Rectangle {
    id: root

    property string title
    // on a picture the words are light and the ground under them dark, in every theme
    property var ink: pictured ? Dark : Livery
    property color titleColor: ink.textPrimary
    property int rise: Spec.heroRise // from the bottom to the title
    property int largest: Spec.heroName
    property real keep: 0 // room at the right that the words leave free
    property int drop: -1 // or from the top
    property var ring: null // the colour of a ring before the title
    property string label // small, at the top: what the title is
    property var point: null // the colour of a point before it
    property string aside // small, at the top right
    property string caption // in the foot
    property bool pictured: false // a picture behind it, so the ground gets darker under the words
    readonly property real tall: stage.height
    readonly property bool upright: tall > width // beside the settings
    property alias back: back.data // the picture, under that ground
    default property alias content: body.data // what is drawn, over it and in its own colours
    property alias front: front.data
    property alias buttons: row.data

    // as large as it can be, and never wider than its place
    readonly property real room: width - 2 * Spec.heroPadding - keep - (ring ? Spec.gap : 0)
    readonly property int fitted: Math.max(Spec.heroNameLeast, Math.min(largest,
        title === "" ? largest : room / (metrics.advanceWidth / Spec.heroName + (ring ? Spec.heroRing : 0))))

    Accessible.role: Accessible.Heading
    Accessible.name: title || Pages.capital(Pages.open)

    implicitHeight: Spec.stage + Spec.foot
    radius: Livery.radiusCard
    color: Livery.bgGroup

    ClippingRectangle {
        id: stage
        width: parent.width
        height: parent.height - Spec.foot
        radius: Livery.radiusCard
        color: Livery.bgControl

        // the window moves with it
        DragHandler {
            target: null
            onActiveChanged: if (active) QsWindow.window.startSystemMove()
        }

        // a light from the top right corner, wider than it is tall
        Shape {
            id: light
            readonly property real reach: Spec.heroLightWide * root.width
            readonly property real flat: Spec.heroLightTall * root.tall / reach
            width: root.width
            height: root.tall / flat
            visible: !root.pictured
            transform: Scale { yScale: light.flat }
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: Spec.heroLightAt * light.width
                    centerY: 0
                    centerRadius: light.reach
                    focalX: centerX
                    focalY: 0
                    GradientStop { position: 0; color: Livery.bgHover }
                    GradientStop { position: Spec.heroLightEnd; color: Livery.bgControl }
                    GradientStop { position: 1; color: Livery.bgControl }
                }
                PathRectangle { width: light.width; height: light.height }
            }
        }
        Item {
            id: back
            anchors.fill: parent
        }
        Rectangle {
            anchors.fill: parent
            visible: root.pictured && (root.title !== "" || root.label !== "")
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Dark.bgGround, Spec.heroShadeTop) }
                GradientStop { position: Spec.heroMiddle; color: Qt.alpha(Dark.bgGround, Spec.heroShadeMiddle) }
                GradientStop { position: 1; color: Qt.alpha(Dark.bgGroup, Spec.heroShadeBottom) }
            }
        }
        Item {
            id: body
            anchors.fill: parent
        }
        Item {
            id: front
            anchors.fill: parent
        }

        component Small: Label {
            type: Livery.typeLabelPointer
            font.pixelSize: Livery.typeCaptionPointer.size * grow
            font.letterSpacing: 0
            color: root.ink.textSecondary
            elide: Text.ElideRight
        }

        Point {
            id: point
            x: Spec.heroPadding
            anchors.verticalCenter: label.verticalCenter
            implicitWidth: Spec.point
            implicitHeight: Spec.point
            flag: root.point ?? root.ink.textPrimary
            visible: root.point !== null
        }
        Small {
            id: label
            x: Spec.heroPadding + (point.visible ? Spec.point + Livery.spaceIconLabel : 0)
            y: Spec.heroLabelTop
            width: root.width - x - Spec.heroPadding - root.keep - (aside.visible ? aside.width + Spec.gap : 0)
            text: root.label
        }
        Small {
            id: aside
            anchors.right: parent.right
            anchors.rightMargin: Spec.heroPadding
            y: Spec.heroLabelTop
            color: root.ink.textTertiary
            text: root.aside
            visible: text !== "" && root.width >= Spec.sampleLeast
        }

        TextMetrics {
            id: metrics
            font.family: name.font.family
            font.weight: name.font.weight
            font.pixelSize: Spec.heroName
            font.letterSpacing: name.type.tracking * Spec.heroName
            text: root.title
        }
        Ring {
            id: ring
            x: Spec.heroPadding
            anchors.verticalCenter: name.verticalCenter
            implicitWidth: Math.round(root.fitted * Spec.heroRing)
            border.width: Math.round(root.fitted * Spec.heroRingLine)
            flag: root.ring ?? root.ink.textPrimary
            visible: root.ring !== null
        }
        Label {
            id: name
            // the letters start where the small ones do, not their box
            x: Spec.heroPadding + (ring.visible ? ring.width + Spec.gap : 0) - Math.round(root.fitted * Spec.heroBearing)
            y: root.drop >= 0 ? root.drop : root.tall - root.rise - height
            width: root.width - x - Spec.heroPadding - root.keep
            grow: 1 // it is as large as fits
            type: Object.assign({}, Livery.typeDisplayLPointer, { size: root.fitted })
            color: root.titleColor
            elide: Text.ElideRight
            text: root.title
            visible: text !== ""
        }
    }

    Item {
        id: foot
        readonly property bool waits: Draft.count > 0 && !Draft.away // away, the menu has them
        // upright there is no room for the words and the page's buttons beside the change
        readonly property bool short: waits && root.upright
        readonly property real free: width - said.x - Spec.gap - (short ? 0 : row.width) - save.width - (save.visible ? Spec.footRight : 0)
        anchors.top: stage.bottom
        width: parent.width
        height: Spec.foot

        // the caption, all of it: where it does not fit, its first part says enough
        TextMetrics {
            id: whole
            font: words.font
            text: root.caption
        }
        Row {
            id: said
            x: Spec.footLeft
            anchors.verticalCenter: parent.verticalCenter
            spacing: Spec.menuRow

            Point {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Spec.point
                implicitHeight: Spec.point
                visible: foot.waits
            }
            Label {
                id: count
                anchors.verticalCenter: parent.verticalCenter
                width: foot.short ? Math.max(0, Math.min(implicitWidth, foot.free - Spec.point - said.spacing)) : implicitWidth
                elide: Text.ElideRight
                font.weight: Livery.typeTitlePointer.weight
                text: Draft.count === 1 ? "1 unsaved change" : `${Draft.count} unsaved changes`
                visible: foot.waits
            }
            // what a change does is worth more here than that it waits
            Label {
                id: words
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, root.upright ? Math.max(0, foot.free) : foot.width - said.x - row.width - save.width - 3 * Spec.gap - (foot.waits ? count.width + Spec.gap : 0))
                type: foot.waits ? Livery.typeCaptionPointer : Livery.typeLabelPointer
                font.pixelSize: Livery.typeCaptionPointer.size * grow
                font.letterSpacing: 0
                color: foot.waits ? look.textTertiary : look.textSecondary
                elide: Text.ElideRight
                text: foot.waits && (Draft.touched === "" || root.caption === "") ? "Only up here until you save"
                    : root.upright && whole.advanceWidth > foot.free ? root.caption.split(" · ")[0] : root.caption
                visible: !foot.short && width >= Math.min(implicitWidth, Spec.rowWords)
            }
        }
        Row {
            id: row
            anchors.right: save.left
            anchors.rightMargin: save.visible ? Livery.spaceChip : 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceChip
            visible: !foot.short
        }
        Row {
            id: save
            anchors.right: parent.right
            anchors.rightMargin: Spec.footRight
            anchors.verticalCenter: parent.verticalCenter
            width: visible ? implicitWidth : 0
            spacing: Livery.spaceChip
            visible: foot.waits

            // the buttons leave with the change: the keyboard stays in the window
            Button {
                kind: "ghost"
                text: "Discard"
                onClicked: { root.forceActiveFocus(); Draft.discard(); }
            }
            Button {
                id: saver
                kind: "primary"
                text: "Save"
                width: Math.max(implicitWidth, Spec.footSave)
                onClicked: { root.forceActiveFocus(); Draft.save(saver); }
            }
        }
    }
}

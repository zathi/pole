import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.center

// What is playing, over its cover; without music, the wallpaper. A wide one also has the
// time. What lies on a picture is chalk in every theme, on a dark shade.
Tile {
    id: root

    readonly property bool wide: width > 2 * height
    readonly property bool music: Players.available
    readonly property bool pictured: image.status === Image.Ready
    readonly property string half: Dates.half(Agenda.now, Dates.twelve).trim()

    ClippingRectangle {
        // its corners are those of its piece, also while that grows
        x: root.cut.x
        y: root.cut.y
        width: root.cut.width
        height: root.cut.height
        radius: Math.min(Livery.radiusCard, width / 2, height / 2)
        color: Dark.bgGroup

        Image {
            id: image
            x: -root.cut.x
            y: -root.cut.y
            width: root.width
            height: root.height
            scale: Spec.zoom + (1 - Spec.zoom) * (root.act.stage?.pieces.split ?? 1)
            source: Players.cover || (Shared.wallpaper ? "file://" + Shared.wallpaper.split("/").map(encodeURIComponent).join("/") : "")
            sourceSize: Qt.size(2 * width, 2 * height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
        Rectangle {
            x: -root.cut.x
            y: root.height - root.cut.y - height
            width: root.width
            height: Spec.shade
            visible: root.pictured && (root.music || root.wide)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Dark.bgPanel, 0) }
                GradientStop { position: Spec.shadeMiddle; color: Qt.alpha(Dark.bgPanel, Spec.shadeMiddleOpacity) }
                GradientStop { position: 1; color: Qt.alpha(Dark.bgPanel, Spec.shadeOpacity) }
            }
        }
    }
    Label {
        anchors.centerIn: parent
        type: Livery.typeCaptionTouch
        color: Dark.textSecondary
        text: "Nothing playing"
        visible: !root.music && !root.wide && !root.pictured
    }

    Column {
        x: Spec.coverWideLeft
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.padding
        spacing: Spec.levelGap
        visible: root.wide

        Label {
            type: Livery.typeBodyTouch
            color: Dark.textPrimary
            text: `${Agenda.weekdays[Agenda.now.getDay()]}, ${Agenda.now.getDate()} ${Dates.months[Agenda.now.getMonth()]}`
        }
        Row {
            spacing: Livery.spaceIconLabel

            Label {
                type: Livery.typeDisplayLPointer
                font.features: ({ tnum: 1 })
                lineHeight: Spec.clockWideLine
                color: Dark.textPrimary
                text: Dates.digits(Agenda.now, Dates.twelve)
            }
            Label {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Spec.clockBottom
                type: Livery.typeSectionPointer
                color: Dark.textBody
                text: root.half
            }
        }
    }

    Column {
        anchors.right: parent.right
        anchors.rightMargin: root.wide ? Spec.coverWideRight : Spec.padding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.wide ? Spec.coverWideBottom : Spec.coverBottom
        width: root.wide ? Spec.coverWideWidth : parent.width - 2 * Spec.padding
        spacing: Spec.coverGap
        visible: root.music

        Column {
            width: parent.width

            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeSectionTouch
                color: Dark.textPrimary
                text: Players.title || Players.source
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeCaptionTouch
                color: Dark.textBody
                text: Players.artist || (Players.title ? Players.source : "")
                visible: text !== ""
            }
        }
        // a stream has no length, so it has no bar
        Sectors {
            width: parent.width
            lit: Dark.textPrimary
            unlit: Dark.lineDefault
            value: Players.length > 0 ? Players.position / Players.length : 0
            visible: Players.length > 0
        }
        Item {
            width: parent.width
            height: Spec.button

            component Play: Round {
                size: Spec.button
                iconSize: Spec.buttonIcon
                tip: name
                ground: "transparent"
                over: Qt.alpha(Dark.textPrimary, Spec.buttonGround)
                ink: enabled ? Dark.textPrimary : Dark.textDisabled
            }

            Play {
                icon: "skipPrevious"
                name: "Previous"
                enabled: Players.current?.canGoPrevious ?? false
                onClicked: Players.previous()
            }
            Play {
                anchors.horizontalCenter: parent.horizontalCenter
                icon: Players.playing ? "pause" : "play"
                name: Players.playing ? "Pause" : "Play"
                ground: Qt.alpha(Dark.textPrimary, Spec.buttonGround)
                over: Qt.alpha(Dark.textPrimary, 2 * Spec.buttonGround)
                enabled: Players.current?.canTogglePlaying ?? false
                onClicked: Players.toggle()
            }
            Play {
                anchors.right: parent.right
                icon: "skipNext"
                name: "Next"
                enabled: Players.current?.canGoNext ?? false
                onClicked: Players.next()
            }
        }
    }
}

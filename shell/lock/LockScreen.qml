import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.lock

// One screen of the lock: the lamps in the island, the time, who you are, the
// password, and three pills. Nothing private shows.
FocusScope {
    id: root

    required property QtObject auth
    property bool asleep: false // standby, over the lock
    readonly property real k: Math.min(width, height) / Spec.height

    focus: true
    Keys.onEscapePressed: Niri.act({ PowerOffMonitors: {} })
    // typing on a button goes to the password
    Keys.onPressed: event => {
        if (event.text > " " && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
            field.take(event.text);
        else
            event.accepted = false;
    }

    Rectangle {
        anchors.fill: parent
        color: Dark.bgGround
    }
    MouseArea {
        anchors.fill: parent
        onClicked: field.take("")
    }

    Item {
        anchors.fill: parent
        opacity: root.auth.open ? 0 : 1
        Behavior on opacity {
            NumberAnimation { duration: Motion.delay }
        }

        Lamps {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Spec.islandTop * root.k
            lit: root.auth.lit
            k: root.k
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Spec.clockTop * parent.height
            spacing: Spec.clockGap * root.k

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeDisplayLPointer
                // the space after the last letter does not count
                anchors.horizontalCenterOffset: font.letterSpacing / 2
                readonly property real size: Spec.clock * root.k
                font.pixelSize: size
                font.letterSpacing: Livery.typeDisplayLPointer.tracking * size
                lineHeight: Math.round(Livery.typeDisplayLPointer.lineHeight * size)
                renderType: Text.CurveRendering
                text: Now.time
            }
            Ruler {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Spec.ruler * root.k
                to: Now.hours
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeBodyTouch
                color: Dark.textSecondary
                text: Now.day
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Spec.fieldTop * parent.height
            spacing: Spec.formGap

            Avatar {
                anchors.horizontalCenter: parent.horizontalCenter
                step: 2
                initials: who.text.slice(0, 1)
            }
            Label {
                id: who
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeTitleTouch
                text: Quickshell.env("USER") ?? ""
            }
            PasswordField {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                focus: true
                auth: root.auth
            }
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Spec.fieldWidth
                height: Livery.sizeHeightKey

                Row {
                    anchors.centerIn: parent
                    spacing: Livery.spacePanel
                    visible: root.auth.problem === ""

                    KeyHint {
                        keys: ["↵"]
                        text: "unlock"
                    }
                    KeyHint {
                        keys: ["esc"]
                        text: "screen off"
                        visible: Niri.available
                    }
                }
                Row {
                    anchors.centerIn: parent
                    spacing: Livery.spaceIconLabel
                    visible: root.auth.problem !== ""

                    Point {
                        anchors.verticalCenter: parent.verticalCenter
                        flag: Dark.signalCritical
                    }
                    Label {
                        type: Livery.typeCaptionPointer
                        color: Dark.textDanger
                        text: root.auth.problem
                    }
                }
            }
        }

        MediaPill {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: Spec.pillMargin
            visible: Options.media && Players.available
        }
        LockPill {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Spec.pillMargin
            visible: Options.count && Now.waiting > 0

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Dark.signalAsk
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                color: Dark.textBody
                text: Now.waiting + " waiting"
            }
        }
        StatusPill {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Spec.pillMargin
            onClosed: field.take("")
        }
    }

    StandbyScreen {
        anchors.fill: parent
        visible: root.asleep
    }
}

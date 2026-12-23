import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.lock

// One screen of the lock: the lamps in the island, the time, who you are, the
// password, and three pills. Nothing private shows.
FocusScope {
    id: root

    required property QtObject auth
    required property string output // the screen's name
    property bool island: true
    property string who: Quickshell.env("USER") ?? ""
    property string verb: "Unlock"
    property var first: null // sees each key before the password does, and says if it took it
    // the login, before any session
    property bool greets: false
    property Component accounts: null // in place of who, when there are several
    property string session // the desktop it goes to, when there is a choice
    property bool asleep: false // standby, over the lock
    readonly property real k: Math.min(width, height) / Spec.height

    // the kit's KeyHint, with text that holds on a picture
    component Hint: Row {
        property alias key: cap.text
        property alias text: does.text

        spacing: Kit.Spec.keyLabelGap

        Keycap { id: cap }
        Label {
            id: does
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Dark.textBody
        }
    }

    focus: true
    Keys.onEscapePressed: Niri.act({ PowerOffMonitors: {} })
    // typing on a button goes to the password
    Keys.onPressed: event => {
        if (event.text > " " && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))
            field.take(event.text);
        else
            event.accepted = false;
    }

    Backdrop {
        anchors.fill: parent
        k: root.k
    }
    MouseArea {
        anchors.fill: parent
        onClicked: field.take("")
    }

    Item {
        anchors.fill: parent

        Lamps {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.island
            output: root.output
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
                color: Dark.textPrimary
                text: Now.time
            }
            Ruler {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Spec.ruler * root.k
                to: Now.hours
                lit: Dark.textPrimary
                mark: Dark.signalCaution
                unlit: Dark.textTertiary // a line's own grey is lost on a picture
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeBodyTouch
                color: Dark.textBody
                text: Now.day
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Spec.fieldTop * parent.height
            spacing: Spec.formGap

            Loader {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.accounts !== null
                sourceComponent: root.accounts
            }
            Avatar {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.accounts === null
                step: 2
                initials: root.who.slice(0, 1)
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.accounts === null
                type: Livery.typeTitleTouch
                color: Dark.textPrimary
                text: root.who
            }
            PasswordField {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                focus: true
                auth: root.auth
                first: root.first
                verb: root.verb
            }
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Spec.fieldWidth
                height: Livery.sizeHeightKey

                Row {
                    anchors.centerIn: parent
                    spacing: Livery.spacePanel
                    visible: root.auth.problem === ""

                    Hint {
                        key: "↵"
                        text: root.verb
                    }
                    Hint {
                        key: "← →"
                        text: "Account"
                        visible: root.accounts !== null
                    }
                    Hint {
                        key: "Tab"
                        text: root.session
                        visible: root.session !== ""
                    }
                    Hint {
                        key: "Esc"
                        text: "Screen off"
                        visible: Niri.available && !root.greets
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
            visible: Options.media && !root.greets && Players.available
        }
        LockPill {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Spec.pillMargin
            visible: Options.count && !root.greets && Now.waiting > 0

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Look.lock.signalAsk
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                color: Look.lock.textBody
                text: Now.waiting + " waiting"
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                width: Math.min(implicitWidth, Spec.noteWidth)
                elide: Text.ElideRight
                color: Look.lock.textPrimary
                text: Now.last
            }
        }
        StatusPill {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Spec.pillMargin
            keyboard: root.greets
            onClosed: field.take("")
        }
    }

    StandbyScreen {
        anchors.fill: parent
        visible: root.asleep
    }
}

import QtQuick
import qs

// Bring files in: drop them, or browse. Each one then gets its own FileRow.
Control {
    id: root

    property string text: "Drop files or "
    property string problem // "over 50 mb"
    readonly property bool over: demo === "hover" || area.containsDrag
    readonly property color ink: !enabled ? root.look.textDisabled : over || ringed ? root.look.textPrimary : root.look.textBody

    signal dropped(var urls)
    signal browsed

    implicitWidth: Spec.sliderWidth
    implicitHeight: Spec.dropHeight + (problem !== "" ? Spec.fieldLabelGap + trouble.implicitHeight : 0)
    radius: Spec.menuRadius
    focused: false
    Accessible.role: Accessible.Button
    Accessible.name: "Drop files or browse"
    onClicked: browsed()

    DropArea {
        id: area
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: event => root.dropped(event.urls)
    }
    Rectangle {
        id: zone
        width: parent.width
        height: Spec.dropHeight
        radius: root.radius
        color: root.over ? root.look.bgHover : "transparent"

        DashedRim {
            anchors.fill: parent
            radius: root.radius
            color: root.problem !== "" ? root.look.signalCaution : !root.enabled ? root.look.lineDefault
                : root.over ? root.look.textTertiary : root.look.textDisabled
        }
        FocusRing {
            on: root.activeFocus && Modality.keys
            around: root.radius
        }
        Column {
            anchors.centerIn: parent
            spacing: Spec.fieldLabelGap
            visible: !root.loading

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "upload"
                size: Spec.dropIcon
                color: root.enabled ? root.look.textSecondary : root.look.textDisabled
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter

                Label {
                    color: root.ink
                    text: root.over ? "Drop to add" : root.text
                }
                Label {
                    color: root.enabled ? root.look.textPrimary : root.look.textDisabled
                    font.underline: true
                    text: "Browse"
                    visible: !root.over
                }
            }
        }
        Loading {
            anchors.centerIn: parent
            visible: root.loading
        }
    }
    Status {
        id: trouble
        anchors.bottom: parent.bottom
        flag: root.look.signalCaution
        text: root.problem
        visible: text !== ""
    }
}

import QtQuick
import qs

// Bring files in: drop them, or browse. Each one then gets its own FileRow.
Control {
    id: root

    property string text: "drop files or "
    property string problem // "over 50 mb"
    readonly property bool over: demo === "hover" || area.containsDrag
    readonly property color ink: !enabled ? Livery.textDisabled : over || ringed ? Livery.textPrimary : Livery.textBody

    signal dropped(var urls)
    signal browsed

    implicitWidth: Spec.sliderWidth
    implicitHeight: Spec.dropHeight + (problem !== "" ? Spec.fieldLabelGap + trouble.implicitHeight : 0)
    radius: Spec.menuRadius
    focused: false
    Accessible.role: Accessible.Button
    Accessible.name: "drop files or browse"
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
        color: root.over ? Livery.bgHover : "transparent"

        DashedRim {
            anchors.fill: parent
            radius: root.radius
            color: root.problem !== "" ? Livery.signalCaution : !root.enabled ? Livery.lineDefault
                : root.over ? Livery.textTertiary : Livery.textDisabled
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
                color: root.enabled ? Livery.textSecondary : Livery.textDisabled
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter

                Label {
                    color: root.ink
                    text: root.over ? "drop to add" : root.text
                }
                Label {
                    color: root.enabled ? Livery.textPrimary : Livery.textDisabled
                    font.underline: true
                    text: "browse"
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
        flag: Livery.signalCaution
        text: root.problem
        visible: text !== ""
    }
}

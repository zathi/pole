import QtQuick
import qs
import qs.kit

// The top of a page inside quick settings: the way back, its name, its switch.
Item {
    id: root

    property string title
    property bool on: false
    property bool usable: true

    signal back
    signal toggled(bool on)

    function take(): void {
        (usable ? toggle : arrow).forceActiveFocus();
    }

    width: parent?.width ?? 0
    implicitHeight: Livery.sizeHeightDefault

    Button {
        id: arrow
        kind: "ghost"
        icon: "previous"
        tip: "Back"
        onClicked: root.back()
    }
    Label {
        x: arrow.width + Livery.spaceIconLabel
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeTitlePointer
        text: root.title
    }
    Toggle {
        id: toggle
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        on: root.on
        enabled: root.usable
        Accessible.name: root.title
        onToggled: on => root.toggled(on)
    }
}

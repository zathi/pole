import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// Livery's mark, and which Pole this is.
Hero {
    id: root

    shaded: false
    caption: "built on livery"
    buttons: [
        Button {
            text: "copy summary"
            onClicked: {
                Quickshell.execDetached(["wl-copy", "--", Computer.summary]);
                finish();
            }
        }
    ]

    Row {
        anchors.centerIn: parent
        spacing: Spec.gap

        Image {
            width: Spec.mark
            height: Spec.mark
            sourceSize: Qt.size(2 * Spec.mark, 2 * Spec.mark)
            source: "livery-mark.svg"
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceChip

            Label {
                type: Livery.typeDisplaySPointer
                color: Dark.textPrimary
                text: "pole"
            }
            Label {
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Dark.textSecondary
                text: Computer.version
            }
        }
    }
}

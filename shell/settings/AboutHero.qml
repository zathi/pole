import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// Livery's mark, and which Pole this is.
Hero {
    id: root

    title: "Pole"
    rise: Spec.aboutRise
    caption: "Built on livery"
    buttons: [
        Button {
            text: "Copy summary"
            onClicked: {
                Quickshell.execDetached(["wl-copy", "--", Computer.summary]);
                finish();
            }
        }
    ]

    Label {
        x: Spec.heroPadding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.heroLabelTop
        type: Livery.typeLabelPointer
        font.pixelSize: Livery.typeCaptionPointer.size * grow
        font.letterSpacing: 0
        color: Livery.textSecondary
        text: Computer.version
    }
    Image {
        anchors.right: parent.right
        anchors.rightMargin: Spec.markRight
        anchors.verticalCenter: parent.verticalCenter
        width: Spec.mark
        height: Spec.mark
        sourceSize: Qt.size(2 * Spec.mark, 2 * Spec.mark)
        source: Livery.theme === "light" ? "livery-mark-paper.svg" : "livery-mark.svg"
        visible: root.width >= Spec.sampleLeast
    }
}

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
        x: root.upright ? (parent.width - width) / 2 : parent.width - width - Spec.markRight
        y: root.upright ? Spec.markTop : (parent.height - height) / 2
        width: root.upright ? Spec.markWide : Spec.mark
        height: width
        sourceSize: Qt.size(2 * Spec.markWide, 2 * Spec.markWide)
        source: Livery.theme === "light" ? "livery-mark-paper.svg" : "livery-mark.svg"
        visible: root.upright || root.width >= Spec.sampleLeast
    }
}

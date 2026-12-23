import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// Livery's mark, and which Pole this is.
Hero {
    id: root

    title: "Pole"
    label: Computer.version
    size: Spec.heroValue
    rise: Spec.heroValueRise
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

    Image {
        anchors.right: parent.right
        anchors.rightMargin: Spec.sampleRight
        y: Spec.sampleTop
        width: Spec.mark
        height: Spec.mark
        sourceSize: Qt.size(2 * Spec.mark, 2 * Spec.mark)
        source: Livery.theme === "light" ? "livery-mark-paper.svg" : "livery-mark.svg"
        opacity: root.rest
        visible: opacity > 0
    }
}

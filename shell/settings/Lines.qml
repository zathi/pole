import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// What was picked, as the lines niri needs. Pole copies them and changes nothing.
Card {
    id: root

    property var lines: [] // nodes
    property string home // where they go in home-manager's module
    property string file // where they go in config.kdl
    property string note
    property string idle: "What you pick turns into lines here"
    property string other: "KDL" // the format that is not Nix
    property string path: NiriFile.shortPath
    property string text: lines.length > 0 ? NiriFile.write(lines) : ""

    signal startOver

    at: "right"
    label: "For niri's config"
    aside: "Pole does not write it"

    SettingRow {
        title: root.text === "" ? "Nothing to copy" : "Copy these lines"
        text: root.text === "" ? root.idle
            : [NiriFile.nix ? `They go in ${root.home}; then rebuild` : `They go in ${root.file} of ${root.path}`,
                root.note].filter(t => t !== "").join(". ")
    }
    Item {
        width: parent?.width ?? 0
        height: code.implicitHeight + 2 * Spec.codePadding
        visible: root.text !== ""

        Label {
            id: code
            x: Spec.codePadding
            y: Spec.codePadding
            width: parent.width - 2 * x
            type: Livery.typeLabelPointer
            font.pixelSize: Livery.typeCaptionPointer.size * grow
            font.letterSpacing: 0
            color: look.textBody
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            text: root.text
        }
    }
    Item {
        width: parent?.width ?? 0
        height: format.height + 2 * Spec.rowPadding

        Segmented {
            id: format
            x: Livery.spacePanel
            y: Spec.rowPadding
            model: ["Nix", root.other]
            current: NiriFile.nix ? 0 : 1
            Accessible.name: "Format"
            onChosen: i => NiriFile.nix = i === 0
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: Livery.spacePanel
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceChip
            visible: root.text !== ""

            Button {
                kind: "ghost"
                text: "Start again"
                onClicked: root.startOver()
            }
            Button {
                text: "Copy"
                onClicked: {
                    Quickshell.execDetached(["wl-copy", "--", root.text]);
                    finish();
                }
            }
        }
    }
}

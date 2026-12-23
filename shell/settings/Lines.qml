import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// What was picked, as the lines niri needs. Pole copies them and changes nothing.
Column {
    id: root

    property var lines: [] // nodes
    property string home // where they go in home-manager's module
    property string file // where they go in config.kdl
    property string note
    property string label: "For niri's config"
    property string idle: "What you pick above turns into lines here; Pole does not change niri's config"
    property string other: "KDL" // the format that is not Nix
    property string path: NiriFile.shortPath
    property string text: lines.length > 0 ? NiriFile.write(lines) : ""

    signal startOver

    spacing: Spec.labelGap

    SmallLabel { text: root.label }
    Group {
        width: parent.width

        SettingRow {
            title: root.text === "" ? "Nothing to copy" : "Copy these lines"
            text: root.text === "" ? root.idle
                : [NiriFile.nix ? `They go in ${root.home}; then rebuild` : `They go in ${root.file} of ${root.path}`,
                    root.note].filter(t => t !== "").join(". ")

            Row {
                spacing: Livery.spaceControls

                Segmented {
                    model: ["Nix", root.other]
                    current: NiriFile.nix ? 0 : 1
                    Accessible.name: "Format"
                    onChosen: i => NiriFile.nix = i === 0
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "ghost"
                    text: "Start again"
                    visible: root.text !== ""
                    onClicked: root.startOver()
                }
                Button {
                    id: copy
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "primary"
                    text: "Copy"
                    visible: root.text !== ""
                    onClicked: {
                        Quickshell.execDetached(["wl-copy", "--", root.text]);
                        finish();
                    }
                }
            }
        }
        Item {
            width: parent.width
            height: code.implicitHeight + 2 * Spec.codePadding
            visible: root.text !== ""

            Label {
                id: code
                x: Spec.codePadding
                y: Spec.codePadding
                width: parent.width - 2 * x
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: look.textBody
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                text: root.text
            }
        }
    }
}

import QtQuick
import qs
import qs.kit
import qs.settings

// Each thing Pole does when asked, its call and its key. A key is set in niri's
// config; what is picked here becomes lines to copy.
Column {
    id: root

    property string query
    readonly property var found: Binds.all.filter(a => query === "" || Pages.has(`${a.title} ${a.id} ${Binds.show(keyOf(a)).join(" ")}`, query))
    readonly property bool any: found.length > 0

    function keyOf(action: var): string {
        return NiriFile.binds[action.id] ?? Binds.of(action.id)?.name ?? action.key;
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Recorder { id: recorder }

    Group {
        width: parent.width

        Repeater {
            model: root.found
            visible: false // the group counts its visible rows

            SettingRow {
                id: row

                required property var modelData
                readonly property var bind: Binds.of(modelData.id)
                readonly property string picked: NiriFile.binds[modelData.id] ?? ""
                readonly property string key: root.keyOf(modelData)
                readonly property string taken: Binds.taken(key, modelData.id)

                title: modelData.title
                text: `pole call ${modelData.args.map(a => a.includes(" ") ? `"${a}"` : a).join(" ")}`
                    + (taken !== "" ? ` · its key is used by ${taken} now` : "")
                changed: picked !== ""

                Row {
                    spacing: Livery.spaceControls

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Livery.spaceIconLabel

                        Repeater {
                            model: Binds.show(row.key)

                            Keycap {
                                required property string modelData
                                text: modelData
                                enabled: row.bind !== null || row.picked !== ""
                            }
                        }
                    }
                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Spec.statusWidth
                        height: status.height

                        Status {
                            id: status
                            flag: row.taken !== "" ? look.signalCaution : row.picked !== "" ? look.signalSelect
                                : row.bind ? look.signalOk : look.textTertiary
                            text: row.taken !== "" ? "conflict" : row.picked !== "" ? "to copy" : row.bind ? "set" : "suggested"
                        }
                    }
                    Button {
                        size: Livery.sizeHeightDense
                        text: "use"
                        visible: !row.bind && row.picked === "" && row.taken === ""
                        onClicked: NiriFile.setBind(row.modelData.id, row.key)
                    }
                    Button {
                        size: Livery.sizeHeightDense
                        text: row.picked !== "" ? "undo" : "change"
                        onClicked: row.picked !== "" ? NiriFile.setBind(row.modelData.id, "") : recorder.record(row.modelData)
                    }
                }
            }
        }
    }

    Lines {
        width: parent.width
        visible: root.query === ""
        lines: NiriFile.bindLines
        home: "wayland.windowManager.niri.settings"
        file: "the binds block"
        note: Object.keys(NiriFile.binds).some(id => Binds.of(id)) ? "take out the keys they had before" : ""
        onStartOver: NiriFile.binds = {}
    }
}

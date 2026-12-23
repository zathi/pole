import QtQuick
import qs
import qs.kit
import qs.settings

// Each thing Pole does when asked, its call and its key. A key is set in niri's
// config; one picked here is kept for when Pole gives it to niri.
Cards {
    id: root

    function keyOf(action: var): string {
        return NiriFile.binds[action.id] ?? Binds.of(action.id)?.name ?? action.key;
    }

    Component.onCompleted: NiriFile.refresh()

    NotYet {}
    Recorder { id: recorder }

    Card {
        at: "top"

        Repeater {
            model: Binds.all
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
                            text: row.taken !== "" ? "Conflict" : row.picked !== "" ? "Picked" : row.bind ? "Set" : "Suggested"
                        }
                    }
                    Button {
                        size: Livery.sizeHeightDense
                        text: "Use"
                        visible: !row.bind && row.picked === "" && row.taken === ""
                        onClicked: NiriFile.setBind(row.modelData.id, row.key)
                    }
                    Button {
                        size: Livery.sizeHeightDense
                        text: row.picked !== "" ? "Undo" : "Change"
                        onClicked: row.picked !== "" ? NiriFile.setBind(row.modelData.id, "") : recorder.record(row.modelData)
                    }
                }
            }
        }
    }
}

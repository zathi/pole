import QtQuick
import qs
import qs.kit

// livery's board 09d: every part in each of the eight states, held still. A dash
// means the part never takes that state.
Item {
    id: root

    readonly property var states: ["rest", "hover", "pressed", "focus", "selected", "disabled", "loading", "error"]
    readonly property var demos: ({ hover: "hover", pressed: "press", focus: "focus" })
    readonly property real nameWidth: 120
    readonly property real cell: (width - 2 * Livery.spaceSection - nameWidth) / 8
    readonly property real partWidth: Math.min(112, cell - Livery.spaceControls)
    readonly property var table: [
        ["button", button, "selected"],
        ["primary button", primary, "selected", "error"],
        ["toggle", toggle, "loading", "error"],
        ["segmented", segmented, "loading", "error"],
        ["checkbox", checkbox, "loading"],
        ["radio", radio, "loading", "error"],
        ["field", field, "pressed", "selected"],
        ["search", search, "pressed", "selected", "error"],
        ["select", select, "selected"],
        ["menu item", menuItem, "loading", "error"],
        ["slider", slider, "selected", "loading", "error"],
        ["settings row", settingRow],
        ["tab", tab, "loading", "error"],
        ["keycap", keycap, "selected", "loading", "error"],
        ["textarea", textarea, "pressed", "selected"],
        ["drop zone", dropZone, "pressed", "selected"],
        ["sidebar item", sidebarItem],
        ["link", link, "pressed", "selected", "disabled", "loading", "error"]
    ]

    implicitHeight: grid.height + 2 * Livery.spaceSection


    // each part reads its state from the cell that loads it
    Component { id: button; Button { width: root.partWidth; text: "save"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; error: state0 === "error"; enabled: state0 !== "disabled" } }
    Component { id: primary; Button { kind: "primary"; text: "keep"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; enabled: state0 !== "disabled" } }
    Component { id: toggle; Toggle { on: state0 === "selected" || state0 === "focus"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: segmented; Segmented { model: ["60", "144"]; current: state0 === "selected" ? 1 : 0; demoIndex: 1; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: checkbox; Checkbox { on: state0 === "selected"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: radio; RadioGroup { model: [""]; current: state0 === "selected" ? 0 : -1; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: field; Field { width: root.partWidth; text: "studio"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "say how to fix it" : ""; enabled: state0 !== "disabled" } }
    Component { id: search; SearchField { width: root.partWidth; slash: false; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; enabled: state0 !== "disabled" } }
    Component { id: select; Select { width: root.partWidth; model: ["1920 × 1080"]; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "pick another" : ""; enabled: state0 !== "disabled" } }
    Component { id: menuItem; Entry { width: root.partWidth; text: "rename"; selected: state0 === "selected"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: slider; Slider { width: root.partWidth; showValue: false; ground: Livery.bgGround; value: 66; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: settingRow; SettingRow { width: root.partWidth; opens: true; title: "scale"; selected: state0 === "selected"; loading: state0 === "loading"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: tab; Tabs { model: ["lyrics"]; current: state0 === "selected" ? 0 : -1; demoIndex: 0; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: keycap; KeyButton { text: "Esc"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: textarea; Textarea { width: root.partWidth; text: "swap the grain"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "shorten it" : ""; enabled: state0 !== "disabled" } }
    Component { id: dropZone; DropZone { width: root.partWidth; text: "drop or "; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "over 50 MB" : ""; enabled: state0 !== "disabled" } }
    Component { id: sidebarItem; Entry { width: root.partWidth; quiet: true; text: "projects"; selected: state0 === "selected"; loading: state0 === "loading"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: link; Link { text: "system"; underlined: false; demo: root.demos[state0] ?? "" } }

    Column {
        id: grid
        x: Livery.spaceSection
        y: Livery.spaceSection
        width: parent.width - 2 * x

        Row {
            leftPadding: root.nameWidth
            Repeater {
                model: root.states
                Label {
                    required property string modelData
                    width: root.cell
                    height: Livery.sizeHeightTouch
                    type: Livery.typeLabelPointer
                    color: Livery.textTertiary
                    text: modelData
                }
            }
        }
        Repeater {
            model: root.table

            Row {
                id: line
                required property var modelData
                height: Math.max(2 * Livery.sizeHeightDefault, childrenRect.height + Livery.spacePanel)

                Label {
                    width: root.nameWidth
                    font.weight: Spec.partWeight
                    text: line.modelData[0]
                }
                Repeater {
                    model: root.states

                    Item {
                        id: slot
                        required property string modelData
                        readonly property bool takes: line.modelData.indexOf(modelData, 2) < 0
                        width: root.cell
                        height: Math.max(Livery.sizeHeightDefault, host.item?.height ?? 0)

                        Loader {
                            id: host
                            readonly property string state0: slot.modelData
                            active: slot.takes
                            sourceComponent: line.modelData[1]
                        }
                        Label {
                            type: Livery.typeLabelPointer
                            color: Livery.textDisabled
                            text: "—"
                            visible: !slot.takes
                        }
                    }
                }
            }
        }
    }
}

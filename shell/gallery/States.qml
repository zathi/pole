import QtQuick
import qs
import qs.kit

// livery's board 09d: every part in each of the eight states, held still. A dash
// means the part never takes that state.
Item {
    id: root

    readonly property var states: ["rest", "hover", "pressed", "focus", "selected", "disabled", "loading", "error"]
    readonly property var titles: ["Rest", "Hover", "Pressed", "Focus", "Selected", "Disabled", "Loading", "Error"]
    readonly property var demos: ({ hover: "hover", pressed: "press", focus: "focus" })
    readonly property real nameWidth: 120
    readonly property real cell: (width - 2 * Livery.spaceSection - nameWidth) / 8
    readonly property real partWidth: Math.min(112, cell - Livery.spaceControls)
    readonly property var table: [
        ["Button", button, "selected"],
        ["Primary button", primary, "selected", "error"],
        ["Toggle", toggle, "loading", "error"],
        ["Segmented", segmented, "loading", "error"],
        ["Checkbox", checkbox, "loading"],
        ["Radio", radio, "loading", "error"],
        ["Field", field, "pressed", "selected"],
        ["Search", search, "pressed", "selected", "error"],
        ["Select", select, "selected"],
        ["Menu item", menuItem, "loading", "error"],
        ["Slider", slider, "selected", "loading", "error"],
        ["Settings row", settingRow],
        ["Tab", tab, "loading", "error"],
        ["Keycap", keycap, "selected", "loading", "error"],
        ["Textarea", textarea, "pressed", "selected"],
        ["Drop zone", dropZone, "pressed", "selected"],
        ["Sidebar item", sidebarItem],
        ["Link", link, "pressed", "selected", "disabled", "loading", "error"]
    ]

    implicitHeight: grid.height + 2 * Livery.spaceSection


    // each part reads its state from the cell that loads it
    Component { id: button; Button { width: root.partWidth; text: "Save"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; error: state0 === "error"; enabled: state0 !== "disabled" } }
    Component { id: primary; Button { kind: "primary"; text: "Keep"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; enabled: state0 !== "disabled" } }
    Component { id: toggle; Toggle { on: state0 === "selected" || state0 === "focus"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: segmented; Segmented { model: ["60", "144"]; current: state0 === "selected" ? 1 : 0; demoIndex: 1; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: checkbox; Checkbox { on: state0 === "selected"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: radio; RadioGroup { model: [""]; current: state0 === "selected" ? 0 : -1; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: field; Field { width: root.partWidth; text: "Studio"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "Say how to fix it" : ""; enabled: state0 !== "disabled" } }
    Component { id: search; SearchField { width: root.partWidth; slash: false; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; enabled: state0 !== "disabled" } }
    Component { id: select; Select { width: root.partWidth; model: ["1920 × 1080"]; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "Pick another" : ""; enabled: state0 !== "disabled" } }
    Component { id: menuItem; Entry { width: root.partWidth; text: "Rename"; selected: state0 === "selected"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: slider; Slider { width: root.partWidth; showValue: false; ground: Livery.bgGround; value: 66; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: settingRow; SettingRow { width: root.partWidth; opens: true; title: "Scale"; selected: state0 === "selected"; loading: state0 === "loading"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: tab; Tabs { model: ["Lyrics"]; current: state0 === "selected" ? 0 : -1; demoIndex: 0; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: keycap; KeyButton { text: "Esc"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: textarea; Textarea { width: root.partWidth; text: "Swap the grain"; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "Shorten it" : ""; enabled: state0 !== "disabled" } }
    Component { id: dropZone; DropZone { width: root.partWidth; text: "Drop or "; demo: root.demos[state0] ?? ""; loading: state0 === "loading"; problem: state0 === "error" ? "Over 50 MB" : ""; enabled: state0 !== "disabled" } }
    Component { id: sidebarItem; Entry { width: root.partWidth; quiet: true; text: "Projects"; selected: state0 === "selected"; loading: state0 === "loading"; error: state0 === "error"; demo: root.demos[state0] ?? ""; enabled: state0 !== "disabled" } }
    Component { id: link; Link { text: "System"; underlined: false; demo: root.demos[state0] ?? "" } }

    Column {
        id: grid
        x: Livery.spaceSection
        y: Livery.spaceSection
        width: parent.width - 2 * x

        Row {
            leftPadding: root.nameWidth
            Repeater {
                model: root.titles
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

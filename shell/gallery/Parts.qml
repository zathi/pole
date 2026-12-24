import QtQuick
import qs
import qs.kit

// Part 2: livery's board 09, live.
Page {
    id: root

    property int rate: 2
    property int view: 0
    property int mode: 1
    property int resolution: 1
    property real volume: 62
    property bool light: true
    property bool hover: true
    property bool sync: true

    Sample {
        width: root.cell
        name: "Button"
        note: "Primary once per surface, last. Hold to delete: press to arm, then hold"
        Row {
            spacing: Livery.spaceIconLabel
            Button { kind: "primary"; text: "Keep"; key: "↵"; onClicked: saved.finish() }
            Button { id: saved; text: "Save"; onClicked: finish() }
            Button { kind: "ghost"; text: "Details" }
            Button { icon: "add"; tip: "Add"; tipKey: "A" }
        }
        HoldButton { text: "Delete"; onConfirmed: root.rate = 0 }
        Row {
            spacing: Livery.spaceIconLabel
            Button { size: Livery.sizeHeightDense; text: "28"; anchors.verticalCenter: parent.verticalCenter }
            Button { text: "32"; anchors.verticalCenter: parent.verticalCenter }
            Button { size: Livery.sizeHeightTouch; text: "44 touch" }
        }
    }
    Sample {
        width: root.cell
        name: "Toggle"
        note: "Applies at once. Space flips it"
        Row {
            spacing: Livery.spacePanel
            Toggle { on: root.light; onToggled: on => root.light = on }
            Toggle { on: !root.light; onToggled: on => root.light = !on }
            Toggle { enabled: false }
        }
    }
    Sample {
        width: root.cell
        name: "Segmented"
        note: "Two to four short values. ← → move and pick"
        Segmented { model: ["60", "144", "165"]; current: root.rate; onChosen: i => root.rate = i }
        Segmented { model: ["Map", "Points", "Off"]; current: root.rate; onChosen: i => root.rate = i }
    }
    Sample {
        width: root.cell
        name: "Checkbox and radio"
        note: "Both need save"
        Row {
            spacing: Livery.spaceGroup
            Checkbox { text: "Off"; on: !root.sync; onToggled: root.sync = !root.sync }
            Checkbox { text: "On"; on: root.sync; onToggled: root.sync = !root.sync }
            Checkbox { text: "Some"; some: true }
        }
        RadioGroup {
            across: true
            model: ["Balanced", "Performance"]
            current: root.mode
            onChosen: i => root.mode = i
        }
    }
    Sample {
        width: root.cell
        name: "Field"
        note: "Checked when you leave it, then as you fix it. Try user@ in the second"
        Field { width: parent.width; label: "Device name"; text: "Studio"; help: "Shown to other devices" }
        Field {
            width: parent.width
            label: "Email"
            text: "user@"
            help: "For sign-in only"
            rule: text => /@./.test(text) ? "" : "Add the part after @"
            Component.onCompleted: verify()
        }
    }
    Sample {
        width: root.cell
        name: "Search"
        note: "/ focuses it, esc clears it, letters you typed go bold"
        SearchField { id: finder; width: parent.width }
        Column {
            width: parent.width
            Repeater {
                model: ["Zed", "Zen Browser", "Resolution"].filter(t => t.toLowerCase().includes(finder.text.toLowerCase()))
                Entry {
                    required property string modelData
                    width: parent.width
                    text: modelData
                    query: finder.text
                }
            }
        }
    }
    Sample {
        width: root.cell
        name: "Select"
        note: "Five or more. Enter or ↓ opens it on the current item"
        Select {
            width: parent.width
            label: "Resolution"
            model: ["3840 × 2160", "2560 × 1440", "2560 × 1080", "1920 × 1200", "1920 × 1080", "1680 × 1050", "1600 × 900", "1440 × 900", "1366 × 768", "1280 × 720"]
            current: root.resolution
            onChosen: i => root.resolution = i
        }
        Select { width: parent.width; model: []; empty: "No outputs found" }
    }
    Sample {
        width: root.cell
        name: "Menu"
        note: "Arrows, Home and End move, Enter picks, Esc gives the keyboard back"
        Button {
            text: "Actions"
            open: actions.opened
            onClicked: actions.open()
            Menu {
                id: actions
                model: actionsList.model
            }
        }
        Item {
            width: actionsList.implicitWidth + 2 * Spec.menuPadding
            height: actionsList.implicitHeight + 2 * Spec.menuPadding
            Surface { anchors.fill: parent; radius: Spec.menuRadius }
            MenuList {
                id: actionsList
                x: Spec.menuPadding
                y: Spec.menuPadding
                width: implicitWidth
                height: implicitHeight
                model: [
                    { text: "Open", shortcut: ["↵"] },
                    { text: "Copy path", shortcut: ["C"] },
                    { text: "Rename", shortcut: ["F2"] },
                    { separator: true },
                    { text: "Delete for good", danger: true }
                ]
            }
        }
    }
    Sample {
        width: root.cell
        name: "Slider"
        note: "Drag, scroll, ← →, Shift for ten. Past an end it stretches"
        Slider { width: parent.width; value: root.volume; onMoved: v => root.volume = v }
        Slider { width: parent.width; value: 100 }
        Slider { width: parent.width; value: 40; enabled: false }
    }
    Sample {
        width: root.cell
        name: "Row and group"
        note: "One setting, one control. The last row opens a page"
        Group {
            width: parent.width
            SettingRow {
                title: "Open on hover"
                text: "Grows one step when the pointer is near"
                Toggle { on: root.hover; onToggled: on => root.hover = on }
            }
            SettingRow { title: "Scale"; text: "Text grows with it"; changed: true; delta: "1 → 1.25" }
            SettingRow { title: "Keybinds"; opens: true; Icon { name: "next"; size: Spec.iconSmall; color: Livery.textTertiary } }
        }
    }
    Sample {
        width: root.cell
        name: "Chip"
        note: "Labels only. The point carries the state"
        Row {
            spacing: Livery.spaceControls
            Chip { text: "Off → on" }
            Chip { tag: true; text: "Suggested" }
        }
        Row {
            spacing: Livery.spaceControls
            Status { text: "Connected" }
            Status { flag: Livery.signalCritical; text: "Recording" }
        }
    }
    Sample {
        width: root.cell
        name: "Meter"
        note: "Sectors for progress, a bar for capacity, a level for sound, points up to three"
        Sectors { width: parent.width; value: 2 / 3 }
        Bar { width: parent.width; value: 0.44 }
        Row {
            spacing: Livery.spacePanel
            Level {}
            Count { count: 7 }
        }
    }
    Sample {
        width: root.cell
        name: "Tabs"
        note: "Change what you see. ← → move, Enter shows"
        Tabs {
            model: ["Now playing", "Lyrics", "Queue"]
            current: root.view
            onChosen: i => root.view = i
        }
    }
    Sample {
        width: root.cell
        name: "Tooltip"
        note: "After 600 ms, no fade. Rest the pointer on the icon"
        Item {
            width: tip.implicitWidth
            height: tip.implicitHeight
            Surface { anchors.fill: parent; radius: Livery.radiusControlS; color: Livery.bgControl }
            TooltipBody { id: tip; text: "Screenshot"; key: "Print" }
        }
        Button { icon: "screenshot"; tip: "Screenshot"; tipKey: "Print" }
    }
    Sample {
        width: root.cell
        name: "Toast"
        note: "Five seconds, longer under the pointer"
        Toast {
            id: toast
            width: parent.width
            title: "Download finished"
            text: "nixos-26.11.iso · 2.4 GB"
            action: "Open"
            finished: true
            Component.onCompleted: { stays = true; open = true; }
        }
        Button { text: "Show again"; onClicked: { toast.stays = false; toast.show(); } }
    }
    Sample {
        width: root.cell
        name: "Dialog"
        note: "The keyboard starts on cancel and never leaves until it closes"
        Button {
            text: "Disconnect"
            onClicked: ask.open()
            Dialog {
                id: ask
                question: "Disconnect Headphones?"
                text: "Sound moves to the speakers"
                answer: "Disconnect"
                onAnswered: close()
            }
        }
    }
    Sample {
        width: root.cell
        name: "Empty state"
        note: "Calm when all is well"
        EmptyState { anchors.horizontalCenter: parent.horizontalCenter }
    }
    Sample {
        width: root.cell
        name: "Keycap"
        note: "Only keys that work right there"
        Row {
            spacing: Livery.spacePanel
            KeyHint { keys: ["Mod", "Space"] }
            KeyHint { keys: ["↵"]; text: "Open" }
            KeyHint { keys: ["Esc"]; text: "Close" }
            KeyHint { keys: ["↑", "↓"]; text: "Move" }
        }
    }
}

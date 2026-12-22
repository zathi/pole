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
        name: "button"
        note: "primary once per surface, last. hold to delete: press to arm, then hold"
        Row {
            spacing: Livery.spaceIconLabel
            Button { kind: "primary"; text: "keep"; key: "↵"; onClicked: saved.finish() }
            Button { id: saved; text: "save"; onClicked: finish() }
            Button { kind: "ghost"; text: "details" }
            Button { icon: "add"; tip: "add"; tipKey: "A" }
        }
        HoldButton { text: "delete"; onConfirmed: root.rate = 0 }
        Row {
            spacing: Livery.spaceIconLabel
            Button { size: Livery.sizeHeightDense; text: "28"; anchors.verticalCenter: parent.verticalCenter }
            Button { text: "32"; anchors.verticalCenter: parent.verticalCenter }
            Button { size: Livery.sizeHeightTouch; text: "44 touch" }
        }
    }
    Sample {
        width: root.cell
        name: "toggle"
        note: "applies at once. Space flips it"
        Row {
            spacing: Livery.spacePanel
            Toggle { on: root.light; onToggled: on => root.light = on }
            Toggle { on: !root.light; onToggled: on => root.light = !on }
            Toggle { enabled: false }
        }
    }
    Sample {
        width: root.cell
        name: "segmented"
        note: "two to four short values. ← → move and pick"
        Segmented { model: ["60", "144", "165"]; current: root.rate; onChosen: i => root.rate = i }
        Segmented { model: ["map", "points", "off"]; current: root.rate; onChosen: i => root.rate = i }
    }
    Sample {
        width: root.cell
        name: "checkbox and radio"
        note: "both need Save"
        Row {
            spacing: Livery.spaceGroup
            Checkbox { text: "off"; on: !root.sync; onToggled: root.sync = !root.sync }
            Checkbox { text: "on"; on: root.sync; onToggled: root.sync = !root.sync }
            Checkbox { text: "some"; some: true }
        }
        RadioGroup {
            across: true
            model: ["balanced", "performance"]
            current: root.mode
            onChosen: i => root.mode = i
        }
    }
    Sample {
        width: root.cell
        name: "field"
        note: "checked when you leave it, then as you fix it. try user@ in the second"
        Field { width: parent.width; label: "device name"; text: "studio"; help: "shown to other devices" }
        Field {
            width: parent.width
            label: "email"
            text: "user@"
            help: "for sign-in only"
            rule: text => /@./.test(text) ? "" : "add the part after @"
            Component.onCompleted: verify()
        }
    }
    Sample {
        width: root.cell
        name: "search"
        note: "/ focuses it, Esc clears it, letters you typed go bold"
        SearchField { id: finder; width: parent.width }
        Column {
            width: parent.width
            Repeater {
                model: ["zed", "zen browser", "resolution"].filter(t => t.includes(finder.text.toLowerCase()))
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
        name: "select"
        note: "five or more. Enter or ↓ opens it on the current item"
        Select {
            width: parent.width
            label: "resolution"
            model: ["3840 × 2160", "2560 × 1440", "2560 × 1080", "1920 × 1200", "1920 × 1080", "1680 × 1050", "1600 × 900", "1440 × 900", "1366 × 768", "1280 × 720"]
            current: root.resolution
            onChosen: i => root.resolution = i
        }
        Select { width: parent.width; model: []; empty: "no outputs found" }
    }
    Sample {
        width: root.cell
        name: "menu"
        note: "arrows, Home and End move, Enter picks, Esc gives the keyboard back"
        Button {
            text: "actions"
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
                    { text: "open", shortcut: ["↵"] },
                    { text: "copy path", shortcut: ["C"] },
                    { text: "rename", shortcut: ["F2"] },
                    { separator: true },
                    { text: "delete for good", danger: true }
                ]
            }
        }
    }
    Sample {
        width: root.cell
        name: "slider"
        note: "drag, scroll, ← →, Shift for ten. past an end it stretches"
        Slider { width: parent.width; value: root.volume; onMoved: v => root.volume = v }
        Slider { width: parent.width; value: 100 }
        Slider { width: parent.width; value: 40; enabled: false }
    }
    Sample {
        width: root.cell
        name: "row and group"
        note: "one setting, one control. the last row opens a page"
        Group {
            width: parent.width
            SettingRow {
                title: "open on hover"
                text: "grows one step when the pointer is near"
                Toggle { on: root.hover; onToggled: on => root.hover = on }
            }
            SettingRow { title: "scale"; text: "text grows with it"; changed: true; delta: "1 → 1.25" }
            SettingRow { title: "keybinds"; opens: true; Icon { name: "next"; size: Spec.iconSmall; color: Livery.textTertiary } }
        }
    }
    Sample {
        width: root.cell
        name: "chip"
        note: "labels only. the point carries the state"
        Row {
            spacing: Livery.spaceControls
            Chip { text: "off → on" }
            Chip { tag: true; text: "suggested" }
        }
        Row {
            spacing: Livery.spaceControls
            Status { text: "connected" }
            Status { flag: Livery.signalCritical; text: "recording" }
        }
    }
    Sample {
        width: root.cell
        name: "meter"
        note: "sectors for progress, a bar for capacity, a level for sound, points up to three"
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
        name: "tabs"
        note: "change what you see. ← → move, Enter shows"
        Tabs {
            model: ["now playing", "lyrics", "queue"]
            current: root.view
            onChosen: i => root.view = i
        }
    }
    Sample {
        width: root.cell
        name: "tooltip"
        note: "after 600 ms, no fade. rest the pointer on the icon"
        Item {
            width: tip.implicitWidth
            height: tip.implicitHeight
            Surface { anchors.fill: parent; radius: Livery.radiusControlS }
            TooltipBody { id: tip; text: "screenshot"; key: "Print" }
        }
        Button { icon: "screenshot"; tip: "screenshot"; tipKey: "Print" }
    }
    Sample {
        width: root.cell
        name: "toast"
        note: "five seconds, longer under the pointer"
        Toast {
            id: toast
            width: parent.width
            title: "download finished"
            text: "nixos-26.11.iso · 2.4 GB"
            action: "open"
            finished: true
            Component.onCompleted: { stays = true; open = true; }
        }
        Button { text: "show again"; onClicked: { toast.stays = false; toast.show(); } }
    }
    Sample {
        width: root.cell
        name: "dialog"
        note: "the keyboard starts on cancel and never leaves until it closes"
        Button {
            text: "disconnect"
            onClicked: ask.open()
            Dialog {
                id: ask
                question: "disconnect Headphones?"
                text: "sound moves to the speakers"
                answer: "disconnect"
                onAnswered: close()
            }
        }
    }
    Sample {
        width: root.cell
        name: "empty state"
        note: "calm when all is well"
        EmptyState { anchors.horizontalCenter: parent.horizontalCenter }
    }
    Sample {
        width: root.cell
        name: "keycap"
        note: "only keys that work right there"
        Row {
            spacing: Livery.spacePanel
            KeyHint { keys: ["Mod", "Space"] }
            KeyHint { keys: ["↵"]; text: "open" }
            KeyHint { keys: ["Esc"]; text: "close" }
            KeyHint { keys: ["↑", "↓"]; text: "move" }
        }
    }
}

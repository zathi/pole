import QtQuick
import qs
import qs.kit

// Part 3: livery's boards 09b, 09e and 09f, live.
Page {
    id: root

    property var picked: [1, 2]
    property string sortKey: "name"
    property bool descending: true
    property int where: 2
    property int pageNumber: 3
    property var when: new Date(2026, 11, 18, 9, 30)
    property bool narrow: false
    property int changes: 2
    readonly property var files: [
        { name: "brand-mark.svg", size: "4.2 KB", bytes: 4300, modified: "12-14 · 22:10", status: { text: "Synced" } },
        { name: "grain.png", size: "1.8 MB", bytes: 1887436, modified: "12-15 · 09:42", status: { text: "Synced" } },
        { name: "tokens.json", size: "12 KB", bytes: 12288, modified: "12-15 · 17:31", status: { text: "Uploading", progress: 2 / 3 } },
        { name: "notch.kdl", size: "860 B", bytes: 860, modified: "12-11 · 14:05", status: { text: "Conflict", flag: Livery.signalCaution } }
    ]
    readonly property var ordered: {
        const by = f => sortKey === "size" ? f.bytes : sortKey === "status" ? f.status.text : f[sortKey];
        const list = files.slice().sort((a, b) => by(a) < by(b) ? -1 : by(a) > by(b) ? 1 : 0);
        return descending ? list : list.reverse();
    }

    Sample {
        width: root.cell
        name: "Data table"
        note: "↑ ↓ rows, Space selects, Enter opens. ↑ again reaches the headers: ← → change column, Enter sorts, again to reverse"
        Table {
            width: parent.width
            columns: [
                { text: "Name", key: "name" },
                { text: "Size", key: "size", width: 88, number: true },
                { text: "Status", key: "status", width: 104, status: true }
            ]
            rows: root.ordered
            selected: root.picked
            sortKey: root.sortKey
            descending: root.descending
            onSorted: key => {
                root.descending = key === root.sortKey ? !root.descending : true;
                root.sortKey = key;
                root.picked = [];
            }
            onSelecting: indexes => root.picked = indexes
            onOpened: drawer.open()
        }
        Label {
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textTertiary
            text: `${root.picked.length} of ${root.files.length} selected`
        }
    }
    Sample {
        width: root.cell
        name: "Textarea"
        note: "Grows, then scrolls. The counter shows only with a limit"
        Textarea {
            width: parent.width
            label: "Note"
            text: "Swap the grain for the finer one before the portfolio goes live."
            help: "Only you see notes"
            limit: 280
            rule: text => text.length > limit ? `Take out ${text.length - limit} letters` : ""
        }
    }
    Sample {
        width: root.cell
        name: "Date and time"
        note: "Type it, or ↓ opens the calendar. Arrows move days, PgUp PgDn months"
        DateField { width: parent.width; label: "Starts"; date: root.when; onChosen: d => root.when = d }
        Calendar { today: new Date(2026, 11, 15); picked: root.when; onChosen: d => root.when = d }
    }
    Sample {
        width: root.cell
        name: "File upload"
        note: "Steps up while a file is over it. Each file has its own sectors"
        DropZone { width: parent.width }
        FileRow { width: parent.width; name: "palette.ase"; size: "48 KB"; progress: 1 / 3 }
        FileRow { width: parent.width; name: "mark.svg"; progress: 1 }
    }
    Sample {
        width: root.cell
        name: "Sidebar"
        note: "↑ ↓ move, Enter goes. Narrow keeps the icons"
        Sidebar {
            width: root.narrow ? implicitWidth : Math.min(implicitWidth, parent.width)
            compact: root.narrow
            model: [
                { group: "Library" },
                { text: "Overview", icon: "apps" },
                { text: "Projects", icon: "folder", count: "12" },
                { text: "Sounds", icon: "sound", count: "6" },
                { text: "Settings", icon: "settings" }
            ]
            current: root.where
            onChosen: i => root.where = i
        }
        Button { size: Livery.sizeHeightDense; text: root.narrow ? "Widen" : "Narrow"; onClicked: root.narrow = !root.narrow }
    }
    Sample {
        width: root.cell
        name: "Breadcrumbs"
        note: "Past four levels the middle folds into a menu"
        Breadcrumbs { model: ["livery", "System", "Components"] }
        Breadcrumbs { model: ["livery", "System", "Parts", "Icons", "Arrows"] }
    }
    Sample {
        width: root.cell
        name: "Pagination"
        note: "The ends and the neighbours. Each page is a stop"
        Pagination {
            pages: 12
            current: root.pageNumber
            range: `${root.pageNumber * 20 - 19}–${root.pageNumber * 20} of 240`
            onChosen: page => root.pageNumber = page
        }
    }
    Sample {
        width: root.cell
        name: "Popover"
        note: "Esc or a click outside closes it, and Tab moves on"
        Button {
            icon: "filter"
            iconSize: Spec.buttonIconPopover
            text: "Filters"
            open: filters.opened
            onClicked: filters.open()

            Popover {
                id: filters
                contentItem: Column {
                    spacing: Spec.fieldGap
                    Checkbox { id: changed; focus: true; small: true; text: "Changed only"; onToggled: on => changed.on = on }
                    Checkbox { id: secret; small: true; text: "Show hidden"; onToggled: on => secret.on = on }
                    Row {
                        anchors.right: parent.right
                        spacing: Spec.fieldLabelGap
                        Button { kind: "ghost"; size: Livery.sizeHeightDense; text: "Clear"; onClicked: changed.on = secret.on = false }
                        Button { kind: "primary"; size: Livery.sizeHeightDense; text: "Apply"; onClicked: filters.close() }
                    }
                }
            }
        }
    }
    Sample {
        width: root.cell
        name: "Drawer"
        note: "From the right edge, and back the way it came"
        Button {
            text: "grain.png"
            onClicked: drawer.open()
            Drawer {
                id: drawer
                title: "grain.png"
                Detail { name: "Size"; value: "1.8 MB" }
                Detail { name: "Pixels"; value: "2048²" }
                Detail { name: "Used in"; value: "3 boards"; mono: false }
            }
        }
    }
    Sample {
        width: root.cell
        name: "Avatar"
        note: "Initials on carbon, all the same"
        Row {
            spacing: Livery.spacePanel
            Avatar { step: 0; initials: "MA"; anchors.verticalCenter: parent.verticalCenter }
            Avatar { initials: "MA"; present: true; anchors.verticalCenter: parent.verticalCenter }
            Avatar { step: 2; initials: "MA" }
            Avatar { anchors.verticalCenter: parent.verticalCenter }
        }
        AvatarStack { people: ["MA", "JV", "LH"]; more: 3 }
    }
    Sample {
        width: root.cell
        name: "Badge"
        note: "Chalk waits for you, carbon only counts, a blue point is new"
        Row {
            spacing: Livery.spaceGroup
            Button {
                icon: "notifications"
                tip: "Notifications"
                Badge { x: parent.width - Livery.spaceControls + Spec.cutout; y: -Spec.badgePadding; count: 3; waiting: true; cut: true }
            }
            Button {
                icon: "mail"
                tip: "Mail"
                Badge { x: parent.width - Spec.presence + Spec.cutout; y: -Spec.cutout; fresh: true; cut: true }
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Livery.spaceIconLabel
                Label { text: "Queue" }
                Badge { anchors.verticalCenter: parent.verticalCenter; count: 12 }
            }
            Badge { anchors.verticalCenter: parent.verticalCenter; count: 12; waiting: true }
        }
    }
    Sample {
        width: root.cell
        name: "Parts of a field"
        note: "Optional, checking, disabled with its reason, read only"
        Field { width: parent.width; label: "Nickname"; optional: true }
        Field { width: parent.width; label: "Username"; text: "user"; checking: true; help: "Checking" }
        Field { width: parent.width; label: "Region"; text: "South America"; enabled: false; help: "Set by your organisation" }
        Field { width: parent.width; label: "Serial"; text: "LV-0B0B-0C33"; readOnly: true; help: "Read only" }
    }
    Sample {
        width: root.cell
        name: "Form"
        note: "Save checks every field, names what is left and goes to the first"
        Form {
            id: form
            width: parent.width
            fields: [email, port]
            onSaved: { root.changes = 0; done.show(); }
            Field {
                id: email
                width: parent.width
                label: "Email"
                text: "user@"
                help: "For sign-in only"
                rule: text => /@./.test(text) ? "" : "Add the part after @"
            }
            Field {
                id: port
                width: parent.width
                label: "Port"
                text: "70000"
                help: "Where it listens"
                rule: text => /^\d+$/.test(text) && +text < 65536 ? "" : "Use a number up to 65535"
            }
            SaveBar {
                width: parent.width
                changes: root.changes
                onSaved: form.save()
                onDiscarded: leave.open()
                Dialog {
                    id: leave
                    question: "Leave without saving?"
                    text: "2 changes will be lost"
                    wayOut: "Stay"
                    answer: "Leave"
                    onAnswered: { root.changes = 0; close(); }
                }
            }
            SaveBar { width: parent.width; saving: true }
        }
        Toast { id: done; width: parent.width; flag: Livery.signalOk; title: "Settings saved" }
        Button { size: Livery.sizeHeightDense; text: "Change again"; visible: root.changes === 0; onClicked: root.changes = 2 }
    }
    Sample {
        width: root.cell
        name: "Command palette"
        note: "Ctrl K here. Esc keeps what you typed for next time"
        Button {
            text: "Open"
            key: "Ctrl K"
            onClicked: palette.open()
            Shortcut {
                sequence: "Ctrl+K"
                onActivated: { Modality.keys = true; palette.open(); }
            }
            Palette {
                id: palette
                readonly property var all: [
                    { group: "Settings", text: "Night light", icon: "nightLight", shortcut: ["Mod", "N"] },
                    { group: "Settings", text: "Sound: now playing", icon: "volume" },
                    { group: "Settings", text: "Display", icon: "brightness" },
                    { group: "Files", text: "nixos-26.11.iso", icon: "file", where: "Downloads" },
                    { group: "Files", text: "unified-grain.png", icon: "file", where: "livery" },
                    { group: "Files", text: "grain.png", icon: "file", where: "livery" }
                ]
                source: query => query === ""
                    ? [Object.assign({}, all[2], { group: "Recent" }), Object.assign({}, all[5], { group: "Recent" }), Object.assign({}, all[0], { group: "Suggested" })]
                    : all.filter(r => r.text.toLowerCase().includes(query.toLowerCase()))
            }
        }
    }
}

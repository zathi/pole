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
        { name: "brand-mark.svg", size: "4.2 kb", bytes: 4300, modified: "12-14 · 22:10", status: { text: "synced" } },
        { name: "grain.png", size: "1.8 mb", bytes: 1887436, modified: "12-15 · 09:42", status: { text: "synced" } },
        { name: "tokens.json", size: "12 kb", bytes: 12288, modified: "12-15 · 17:31", status: { text: "uploading", progress: 2 / 3 } },
        { name: "notch.kdl", size: "860 b", bytes: 860, modified: "12-11 · 14:05", status: { text: "conflict", flag: Livery.signalCaution } }
    ]
    readonly property var ordered: {
        const by = f => sortKey === "size" ? f.bytes : sortKey === "status" ? f.status.text : f[sortKey];
        const list = files.slice().sort((a, b) => by(a) < by(b) ? -1 : by(a) > by(b) ? 1 : 0);
        return descending ? list : list.reverse();
    }

    Sample {
        width: root.cell
        name: "data table"
        note: "↑ ↓ rows, space selects, enter opens. ↑ again reaches the headers: ← → change column, enter sorts, again to reverse"
        Table {
            width: parent.width
            columns: [
                { text: "name", key: "name" },
                { text: "size", key: "size", width: 88, number: true },
                { text: "status", key: "status", width: 104, status: true }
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
        name: "textarea"
        note: "grows, then scrolls. the counter shows only with a limit"
        Textarea {
            width: parent.width
            label: "note"
            text: "Swap the grain for the finer one before the portfolio goes live."
            help: "only you see notes"
            limit: 280
            rule: text => text.length > limit ? `take out ${text.length - limit} letters` : ""
        }
    }
    Sample {
        width: root.cell
        name: "date and time"
        note: "type it, or ↓ opens the calendar. arrows move days, pgup pgdn months"
        DateField { width: parent.width; label: "starts"; date: root.when; onChosen: d => root.when = d }
        Calendar { today: new Date(2026, 11, 15); picked: root.when; onChosen: d => root.when = d }
    }
    Sample {
        width: root.cell
        name: "file upload"
        note: "steps up while a file is over it. each file has its own sectors"
        DropZone { width: parent.width }
        FileRow { width: parent.width; name: "palette.ase"; size: "48 kb"; progress: 1 / 3 }
        FileRow { width: parent.width; name: "mark.svg"; progress: 1 }
    }
    Sample {
        width: root.cell
        name: "sidebar"
        note: "↑ ↓ move, enter goes. narrow keeps the icons"
        Sidebar {
            width: root.narrow ? implicitWidth : Math.min(implicitWidth, parent.width)
            compact: root.narrow
            model: [
                { group: "library" },
                { text: "overview", icon: "apps" },
                { text: "projects", icon: "folder", count: "12" },
                { text: "sounds", icon: "sound", count: "6" },
                { text: "settings", icon: "settings" }
            ]
            current: root.where
            onChosen: i => root.where = i
        }
        Button { size: Livery.sizeHeightDense; text: root.narrow ? "widen" : "narrow"; onClicked: root.narrow = !root.narrow }
    }
    Sample {
        width: root.cell
        name: "breadcrumbs"
        note: "past four levels the middle folds into a menu"
        Breadcrumbs { model: ["livery", "system", "components"] }
        Breadcrumbs { model: ["livery", "system", "parts", "icons", "arrows"] }
    }
    Sample {
        width: root.cell
        name: "pagination"
        note: "the ends and the neighbours. each page is a stop"
        Pagination {
            pages: 12
            current: root.pageNumber
            range: `${root.pageNumber * 20 - 19}–${root.pageNumber * 20} of 240`
            onChosen: page => root.pageNumber = page
        }
    }
    Sample {
        width: root.cell
        name: "popover"
        note: "esc or a click outside closes it, and tab moves on"
        Button {
            icon: "filter"
            iconSize: Spec.buttonIconPopover
            text: "filters"
            open: filters.opened
            onClicked: filters.open()

            Popover {
                id: filters
                contentItem: Column {
                    spacing: Spec.fieldGap
                    Checkbox { id: changed; focus: true; small: true; text: "changed only"; onToggled: on => changed.on = on }
                    Checkbox { id: secret; small: true; text: "show hidden"; onToggled: on => secret.on = on }
                    Row {
                        anchors.right: parent.right
                        spacing: Spec.fieldLabelGap
                        Button { kind: "ghost"; size: Livery.sizeHeightDense; text: "clear"; onClicked: changed.on = secret.on = false }
                        Button { kind: "primary"; size: Livery.sizeHeightDense; text: "apply"; onClicked: filters.close() }
                    }
                }
            }
        }
    }
    Sample {
        width: root.cell
        name: "drawer"
        note: "from the right edge, and back the way it came"
        Button {
            text: "grain.png"
            onClicked: drawer.open()
            Drawer {
                id: drawer
                title: "grain.png"
                Detail { name: "size"; value: "1.8 mb" }
                Detail { name: "pixels"; value: "2048²" }
                Detail { name: "used in"; value: "3 boards"; mono: false }
            }
        }
    }
    Sample {
        width: root.cell
        name: "avatar"
        note: "initials on carbon, all the same"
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
        name: "badge"
        note: "chalk waits for you, carbon only counts, a blue point is new"
        Row {
            spacing: Livery.spaceGroup
            Button {
                icon: "notifications"
                tip: "notifications"
                Badge { x: parent.width - Livery.spaceControls + Spec.cutout; y: -Spec.badgePadding; count: 3; waiting: true; cut: true }
            }
            Button {
                icon: "mail"
                tip: "mail"
                Badge { x: parent.width - Spec.presence + Spec.cutout; y: -Spec.cutout; fresh: true; cut: true }
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Livery.spaceIconLabel
                Label { text: "queue" }
                Badge { anchors.verticalCenter: parent.verticalCenter; count: 12 }
            }
            Badge { anchors.verticalCenter: parent.verticalCenter; count: 12; waiting: true }
        }
    }
    Sample {
        width: root.cell
        name: "parts of a field"
        note: "optional, checking, disabled with its reason, read only"
        Field { width: parent.width; label: "nickname"; optional: true }
        Field { width: parent.width; label: "username"; text: "user"; checking: true; help: "checking" }
        Field { width: parent.width; label: "region"; text: "south america"; enabled: false; help: "set by your organisation" }
        Field { width: parent.width; label: "serial"; text: "LV-0B0B-0C33"; readOnly: true; help: "read only" }
    }
    Sample {
        width: root.cell
        name: "form"
        note: "save checks every field, names what is left and goes to the first"
        Form {
            id: form
            width: parent.width
            fields: [email, port]
            onSaved: { root.changes = 0; done.show(); }
            Field {
                id: email
                width: parent.width
                label: "email"
                text: "user@"
                help: "for sign-in only"
                rule: text => /@./.test(text) ? "" : "add the part after @"
            }
            Field {
                id: port
                width: parent.width
                label: "port"
                text: "70000"
                help: "where it listens"
                rule: text => /^\d+$/.test(text) && +text < 65536 ? "" : "use a number up to 65535"
            }
            SaveBar {
                width: parent.width
                changes: root.changes
                onSaved: form.save()
                onDiscarded: leave.open()
                Dialog {
                    id: leave
                    question: "leave without saving?"
                    text: "2 changes will be lost"
                    wayOut: "stay"
                    answer: "leave"
                    onAnswered: { root.changes = 0; close(); }
                }
            }
            SaveBar { width: parent.width; saving: true }
        }
        Toast { id: done; width: parent.width; flag: Livery.signalOk; title: "settings saved" }
        Button { size: Livery.sizeHeightDense; text: "change again"; visible: root.changes === 0; onClicked: root.changes = 2 }
    }
    Sample {
        width: root.cell
        name: "command palette"
        note: "ctrl k here. esc keeps what you typed for next time"
        Button {
            text: "open"
            key: "ctrl k"
            onClicked: palette.open()
            Shortcut {
                sequence: "Ctrl+K"
                onActivated: { Modality.keys = true; palette.open(); }
            }
            Palette {
                id: palette
                readonly property var all: [
                    { group: "settings", text: "night light", icon: "nightLight", shortcut: ["mod", "n"] },
                    { group: "settings", text: "sound: now playing", icon: "volume" },
                    { group: "settings", text: "display", icon: "brightness" },
                    { group: "files", text: "nixos-26.11.iso", icon: "file", where: "downloads" },
                    { group: "files", text: "unified-grain.png", icon: "file", where: "livery" },
                    { group: "files", text: "grain.png", icon: "file", where: "livery" }
                ]
                source: query => query === ""
                    ? [Object.assign({}, all[2], { group: "recent" }), Object.assign({}, all[5], { group: "recent" }), Object.assign({}, all[0], { group: "suggested" })]
                    : all.filter(r => r.text.includes(query.toLowerCase()))
            }
        }
    }
}

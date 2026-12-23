import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// One page: its preview, which stays, and under it or beside it its tabs and its
// cards, which scroll.
Item {
    id: root

    required property var page
    readonly property var tabs: Pages.under(page.name)?.tabs ?? []
    readonly property var names: Pages.names(page)
    readonly property var changed: [...new Set(names.concat(page.own ?? []))].filter(n => Draft.changed(n))
    property var before: null // what the reset took away, while it can come back
    // what turns on all that is here, and whether it is
    readonly property bool switched: Pages.switches(page.name)
    readonly property bool on: !switched || Draft.base[page.power]

    // the preview beside the settings, where you picked that and there is room for it
    property bool folded: false // the menu
    readonly property int beside: folded ? Spec.stageSideLess : Spec.stageSide
    readonly property bool sided: Config.now.settingsPreview === "side" && width - beside - Spec.margin >= Spec.besideLeast
    readonly property rect above: sided ? Qt.rect(0, 0, beside, height - Spec.margin)
        : Qt.rect(0, 0, width, (page.tall ? Spec.stageScreens : Spec.stage) + Spec.foot)
    readonly property rect below: sided ? Qt.rect(above.width + Spec.margin, 0, width - above.width - Spec.margin, height)
        : Qt.rect(0, above.height + Spec.margin, width, height - above.height - Spec.margin)

    signal went(string page)

    // to a setting by its name, or to anything here with that title
    function reveal(what: string): void {
        Pages.found = what;
        Qt.callLater(() => {
            const it = seek(column, what);
            if (it)
                show(it);
        });
    }
    function seek(item: Item, what: string): Item {
        for (const child of item.children) {
            if (!child.visible)
                continue;
            const it = child.name === what || child.title === what || child.label === what ? child : seek(child, what);
            if (it)
                return it;
        }
        return null;
    }
    function show(item: Item): void {
        const y = item.mapToItem(scroll.contentItem, 0, 0).y;
        if (y < scroll.contentY || y + item.height > scroll.contentY + scroll.height)
            scroll.contentY = Math.max(0, Math.min(scroll.contentHeight - scroll.height, y - Spec.cardHead));
    }

    onPageChanged: {
        Pages.found = "";
        before = null;
        scroll.contentY = 0;
    }

    Timer {
        id: undo
        interval: Livery.durationUndo
        onTriggered: root.before = null
    }

    Loader {
        id: banner
        x: root.above.x
        y: root.above.y
        width: root.above.width
        height: root.above.height
        source: Pages.hero
        onLoaded: arrive.restart()

        NumberAnimation {
            id: arrive
            target: banner
            property: "opacity"
            from: 0
            to: 1
            duration: Motion.fade
        }
    }

    ScrollArea {
        id: scroll
        x: root.below.x - Spec.bleed
        y: root.below.y - Spec.bleed
        width: root.below.width + 2 * Spec.bleed
        height: root.below.height + Spec.bleed
        contentHeight: column.y + column.height + Spec.margin

        Column {
            id: column
            x: Spec.bleed
            y: Spec.bleed
            width: root.below.width
            spacing: Spec.margin

            PageTabs {
                visible: root.tabs.length > 1
                pages: root.tabs
                current: root.tabs.indexOf(root.page.name)
                onChosen: page => root.went(page)
            }

            Card {
                visible: Config.broken || Config.unsaved

                SettingRow {
                    title: "settings.json cannot be read"
                    text: "It has a mistake in it, so new choices last only until Pole closes. Fix the file, or start over with the defaults"
                    error: true
                    visible: Config.broken

                    HoldButton {
                        text: "Start over"
                        onConfirmed: Config.startOver()
                    }
                }
                SettingRow {
                    title: "settings.json cannot be saved"
                    text: "New choices last only until Pole closes"
                    error: true
                    visible: Config.unsaved
                }
            }
            Card {
                visible: root.switched

                SettingRow {
                    readonly property string name: root.page.power ?? ""
                    readonly property var over: Draft.profileSet(Config.profile)[name] // the profile in force has its own
                    title: Pages.settings[name]?.title ?? ""
                    text: over === undefined ? Pages.settings[name]?.text ?? ""
                        : `${Pages.capital(Config.profile)} has its own: ${Pages.say(name, over)}. This is for the rest of the time`
                    least: Spec.powerRow

                    BigToggle {
                        on: root.on
                        Accessible.name: parent.parent.title
                        onToggled: on => {
                            Draft.put({ [root.page.power]: on });
                            Draft.show(root.page.power, "");
                        }
                    }
                }
            }

            // out of reach, and dim, until it is on (board O1)
            Column {
                width: parent.width
                spacing: Spec.margin
                enabled: root.on
                opacity: root.on ? 1 : Spec.powerOff
                Behavior on opacity { NumberAnimation { duration: Motion.morph } }

                Column {
                    id: wide
                    width: parent.width
                    spacing: Spec.margin
                    visible: rows.item?.cards.some(c => c.at === "top") ?? false
                }
                Grid {
                    id: columns
                    width: parent.width
                    columns: width < Spec.twoColumns ? 1 : 2
                    spacing: Spec.margin

                    component Side: Column {
                        id: side

                        property string at

                        readonly property real part: root.page.part ?? 1 // of the first, to 1 of the second

                        width: columns.columns === 1 ? columns.width
                            : (columns.width - columns.spacing) * (at === "left" ? part : 1) / (part + 1)
                        spacing: Spec.margin

                        Repeater {
                            model: root.page.groups.filter(g => g[2] === side.at)

                            Card {
                                id: group

                                required property var modelData

                                label: modelData[0]
                                visible: modelData[1].some(n => Pages.shows(n))

                                Repeater {
                                    model: group.modelData[1]
                                    visible: false // the card counts its visible rows

                                    Setting {
                                        required property string modelData
                                        name: modelData
                                        visible: Pages.shows(name)
                                    }
                                }
                            }
                        }
                    }
                    Side { id: left; at: "left" }
                    Side { id: right; at: "right" }
                }
                Column {
                    id: last
                    width: parent.width
                    spacing: Spec.margin
                    visible: rows.item?.cards.some(c => c.at === "bottom") ?? false
                }
            }

            Item {
                width: parent.width
                height: Livery.sizeHeightDefault
                visible: root.changed.length > 0 || root.before !== null

                Label {
                    x: Livery.spacePanel
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeCaptionPointer
                    color: look.textTertiary
                    text: root.changed.length === 0 ? "As it came" : root.changed.length === 1 ? "1 setting here is not as it came" : `${root.changed.length} settings here are not as they came`
                }
                HoldButton {
                    anchors.right: parent.right
                    text: root.changed.length === 1 ? "Reset it" : "Reset them"
                    verb: "reset"
                    visible: root.changed.length > 0
                    onConfirmed: {
                        root.before = root.changed.reduce((all, n) => Object.assign(all, { [n]: Draft.base[n] }), {});
                        undo.restart();
                        Draft.reset(root.changed);
                    }
                }
                Button {
                    anchors.right: parent.right
                    text: "Undo reset"
                    visible: root.before !== null && root.changed.length === 0
                    onClicked: {
                        Draft.put(root.before);
                        root.before = null;
                    }
                }
            }
        }
    }

    // the cards the page draws itself, each into its place
    Loader {
        id: rows
        source: root.page.rows ?? ""
        onLoaded: {
            for (const card of item.cards)
                card.parent = ({ top: wide, left, right, bottom: last })[card.at];
        }
    }
}

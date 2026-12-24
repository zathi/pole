import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The settings: a window like any other, which niri keeps with the rest.
Scope {
    id: root

    // stays open, on its page, when an edit reloads the shell
    PersistentProperties {
        id: kept
        property bool open: false
        property string page: "appearance"
        reloadableId: "settings"
    }

    // "" is the last page
    function go(page: string): void {
        if (page !== "")
            kept.page = page;
        if (kept.open)
            loader.item?.raise();
        kept.open = true;
    }

    Component.onCompleted: Shared.offer("settings")

    Connections {
        target: Shared
        function onOpenChanged(): void {
            if (Shared.open !== "settings")
                return;
            root.go(Pages.find(Shared.page) ? Shared.page : "");
            Shared.hide("settings");
        }
    }

    Binding {
        target: Dates
        property: "twelve"
        value: Config.now.clock === "12"
    }
    Binding {
        target: Dates
        property: "first"
        value: Config.now.weekStart === "sunday" ? 0 : 1
    }
    Binding {
        target: Dates
        property: "numbered"
        value: Config.now.weekNumbers
    }
    Binding {
        target: Config
        property: "profile"
        value: Profiles.active
    }
    Binding {
        target: Config
        property: "day"
        value: Config.within(Profiles.minute, Config.minutes(Config.base.dayFrom), Config.minutes(Config.base.dayTo))
    }
    PowerGuard {}
    Binding {
        target: TextSize
        property: "scale"
        value: Config.now.textSize / 100
    }
    readonly property bool warm: NightLight.due // a singleton is not there until something asks
    Binding {
        target: Pages
        property: "open"
        value: kept.page
    }
    Connections {
        target: Reminders
        function onDue(text: string): void { Shared.soon("reminder", text); }
    }
    Connections {
        target: Weather
        function onRainComing(text: string): void { Shared.soon("rain", text); }
    }
    Logins {}
    Welcome {}

    IpcHandler {
        target: "privacy"

        // on until the next one, then back to while sharing
        function toggle(): string {
            Config.set("privacyMode", Config.now.privacyMode === "on" ? "sharing" : "on");
            return Pages.say("privacyMode", Config.now.privacyMode);
        }
    }
    IpcHandler {
        target: "profile"

        function use(name: string): string {
            if (!Profiles.names.includes(name))
                return "the profiles are " + Profiles.names.join(", ");
            Profiles.use(name);
            return "";
        }
        function stop(): void {
            Profiles.stop();
        }
        function now(): string {
            return Profiles.active || "none";
        }
    }
    IpcHandler {
        target: "settings"

        function open(page: string): string {
            // "lock" is enough for "lock & login"; a page of the menu opens on its first tab
            const starts = p => p.name.toLowerCase().startsWith(page.toLowerCase());
            const to = page === "" ? "" : (Pages.all.find(starts)?.name ?? Pages.menu.find(starts)?.tabs[0]
                ?? Pages.moved[Object.keys(Pages.moved).find(name => starts({ name }))]);
            if (to === undefined)
                return "the pages are " + Pages.all.map(p => p.name).join(", ");
            Shared.show("settings", to);
            return "";
        }
        function close(): void {
            kept.open = false;
        }
    }

    LazyLoader {
        id: loader
        active: kept.open

        FloatingWindow {
            property bool grows: true // the text, see TextSize.qml
            id: window

            // niri knows it by its title and our process
            readonly property var own: Object.values(Niri.windows).find(w => w.pid === Quickshell.processId && w.title === title) ?? null
            readonly property int number: own?.id ?? -1
            property bool placed: false
            readonly property int startWidth: Math.min(Spec.width, (screen?.width ?? Spec.width) - 2 * Spec.gap)
            readonly property int startHeight: Math.min(Spec.height, (screen?.height ?? Spec.height) - 2 * Livery.spacePage)

            function raise(): void {
                if (number >= 0)
                    Niri.focusWindow(number);
            }

            title: "Pole settings"
            implicitWidth: startWidth
            implicitHeight: startHeight
            // niri floats a window that has one size only. Once it is there, it
            // can take any other.
            minimumSize: !placed ? Qt.size(startWidth, startHeight)
                : own?.is_floating ?? true ? Qt.size(Math.min(Spec.minWidth, startWidth), Math.min(Spec.minHeight, startHeight))
                : Qt.size(Spec.minColumn, 0)
            maximumSize: placed ? Qt.size(Spec.anySize, Spec.anySize) : Qt.size(startWidth, startHeight)
            color: Livery.theme === "light" ? Livery.bgGround : Livery.bgPanel // there the cards are bgPanel
            onVisibleChanged: if (!visible) kept.open = false
            onNumberChanged: if (number >= 0) placed = true

            // a click on a window beside or behind it: it takes its place among them
            Connections {
                target: Niri
                function onFocusedWindowChanged(): void {
                    const other = Niri.focusedWindow;
                    if (window.placed && window.own?.is_floating && other && other.id !== window.number
                            && other.workspace_id === window.own.workspace_id)
                        Niri.act({ MoveWindowToTiling: { id: window.number } });
                }
            }

            Grain { anchors.fill: parent }
            Item {
                id: body
                anchors.fill: parent
                focus: true

                // a field keeps what is in it when it loses the keyboard
                function save(): void {
                    forceActiveFocus();
                    Draft.save(null);
                }

                Keys.onPressed: event => {
                    Modality.keys = true;
                    if (event.key !== Qt.Key_Escape)
                        return;
                    kept.open = false;
                    event.accepted = true;
                }

                Side {
                    id: side
                    x: Spec.margin
                    y: Spec.margin
                    width: implicitWidth
                    height: parent.height - 2 * y
                    compact: window.width < Spec.fold
                    page: kept.page
                    z: 1
                    onChosen: (page, what) => {
                        kept.page = page;
                        if (what !== "")
                            Qt.callLater(() => view.reveal(what));
                    }
                }
                PageView {
                    id: view
                    x: side.x + side.width + Spec.margin
                    y: Spec.margin
                    folded: side.compact
                    width: parent.width - x - Spec.margin
                    height: parent.height - y
                    page: Pages.find(kept.page) ?? Pages.find("appearance")
                    onWent: page => kept.page = page
                }
                Shortcut {
                    sequences: [StandardKey.Save]
                    onActivated: body.save()
                }

                // the corners resize it
                Repeater {
                    model: [Qt.TopEdge | Qt.LeftEdge, Qt.TopEdge | Qt.RightEdge, Qt.BottomEdge | Qt.LeftEdge, Qt.BottomEdge | Qt.RightEdge]

                    MouseArea {
                        required property int modelData
                        readonly property bool east: modelData & Qt.RightEdge
                        readonly property bool south: modelData & Qt.BottomEdge
                        x: east ? body.width - width : 0
                        y: south ? body.height - height : 0
                        width: Spec.corner
                        height: Spec.corner
                        cursorShape: east === south ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                        onPressed: window.startSystemResize(modelData)
                    }
                }
            }
        }
    }
}

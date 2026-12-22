import QtQuick
import QtQuick.Templates as T
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.pills

// A right click on an app of the dock: its windows, what it offers itself, and
// what Pole does with it. Centred over the app.
Menu {
    id: root

    property var rows: [] // as they were when it opened

    readonly property int lines: rows.filter(r => r.separator).length

    function ask(key: string, output: string): void {
        const app = Apps.all[key];
        if (!app)
            return;
        const active = Niri.focusedWorkspace?.active_window_id ?? -1;
        const here = Niri.on(output).find(w => w.is_active)?.id ?? -1;
        const away = app.windows.filter(id => Niri.windows[id].workspace_id !== here);
        const many = app.windows.length > 1;
        const sound = Sounds.of(app);
        const quiet = Sounds.muted(sound);
        const own = app.entry?.actions ?? [];
        // the app's own way to open a window, when it says it has one
        const another = own.find(a => /^new-?window$/i.test(a.id));

        const groups = [
            app.windows.map(id => ({ text: Niri.windows[id].title || app.name, window: id,
                run: () => Niri.focusWindow(id) })),
            [
                app.entry && { text: app.windows.length > 0 ? "new window" : "open",
                    run: () => Apps.start(app.windows.length > 0 && another ? another.command : app.entry.command) },
                ...own.filter(a => a !== another).map(a => ({ text: a.name, run: () => Apps.start(a.command) }))
            ],
            [
                away.length > 0 && { text: away.length > 1 ? "bring all here" : "bring here", run: () => Apps.bring(away, here) },
                sound.length > 0 && { text: quiet ? "unmute" : "mute", run: () => Sounds.mute(sound, !quiet) },
                app.entry && (Apps.isPinned(key) ? { text: "unpin from dock", run: () => Apps.unpin(key) }
                    : { text: "pin to dock", run: () => Apps.pin(key) })
            ],
            [app.windows.length > 0 && { text: many ? "close all" : "close", run: () => app.windows.forEach(id => Apps.close(id)) }]
        ].map(group => group.filter(row => row)).filter(group => group.length > 0);

        rows = groups.reduce((all, group) => all.length > 0 ? [...all, { separator: true }, ...group] : group, []);
        current = rows.findIndex(row => row.window === active);
        open();
    }

    model: rows
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnReleaseOutsideParent // a press would lose the next clicks
    onChosen: index => rows[index].run()

    x: ((parent?.width ?? 0) - width) / 2
    y: -height - Kit.Spec.anchorGap
    // as wide as the longest title, up to a point
    contentWidth: Math.min(Spec.menuWidest, rows.reduce((most, row) =>
        Math.max(most, written.advanceWidth(row.text ?? "") + around_), Kit.Spec.menuWidth))
    // the last one closes the app, so it is never below the fold
    contentHeight: (rows.length - lines) * Livery.sizeHeightDefault + lines * (2 * Kit.Spec.menuSeparator + Kit.Spec.line)
        + (rows.length - 1) * Kit.Spec.menuGap

    readonly property int around_: 2 * Kit.Spec.menuItemPadding + Kit.Spec.fieldPoint + Kit.Spec.fieldGap

    FontMetrics {
        id: written
        font: probe.font
    }
    Label {
        id: probe
        visible: false
    }
}

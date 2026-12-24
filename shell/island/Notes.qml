pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config
import qs.services
import qs.island

// Notifications as moments. The list itself stays in the service, for the
// notification centre.
Singleton {
    id: root

    property bool on: false // the island, or the corner, is up and can show them

    // a click on it: a reply, the app's own action, or nothing
    function answers(note: Notification): string {
        return !note ? "" : note.hasInlineReply ? "reply" : open(note) ? "open" : "";
    }
    function open(note: Notification): NotificationAction {
        return note?.actions.find(a => a.identifier === "default") ?? null;
    }

    // a moment of the critical kind, or a notification its app calls critical: both red
    function critical(moment: var): bool {
        return moment?.kind === "critical"
            || (moment?.kind === "notification" && moment.what?.urgency === NotificationUrgency.Critical);
    }

    // it asks you to say yes or no
    function invites(note: Notification): bool {
        return !!note && (/^call\.incoming|invit/.test(note.hints["category"] ?? "") || note.actions.some(a => /^(accept|rsvp)/i.test(a.identifier)));
    }

    // its app wants none, or plays its own
    function silent(note: Notification): bool {
        const hints = note.hints;
        return !!hints["suppress-sound"] || !!hints["sound-file"] || !!hints["sound-name"];
    }

    // one line of plain words, whatever the app sent
    function plain(text: string): string {
        return text.replace(/<br\s*\/?>/gi, " ").replace(/<\/?[a-z][^>]*>/gi, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").replace(/\s+/g, " ").trim();
    }

    // The words of one: the message first, then its app and the rest. Pole's three places
    // that show one read the same.
    function said(note: Notification): var {
        const app = plain(note?.appName ?? "");
        if (Privacy.hides("notifications"))
            return { title: "New notification", under: app, app, from: "" };
        const from = plain(note?.summary ?? ""), body = plain(note?.body ?? "");
        const lone = !from || from === app && body !== ""; // the app says only its name
        const title = lone ? body || app : from;
        return { title, under: [title === app ? "" : app, lone ? "" : body].filter(t => t).join(" · "), app, from: lone ? "" : from };
    }
    // who and what on one line
    function whole(note: Notification): string {
        const words = said(note);
        return Privacy.hides("notifications") || !words.from ? words.title
            : [words.from, plain(note?.body ?? "")].filter(t => t).join(": ");
    }
    // for an app without an icon, by the category it gives
    function glyph(note: Notification): string {
        const category = Privacy.hides("notifications") ? "" : note?.hints["category"] ?? "";
        const found = [["transfer.complete", "done"], ["transfer", "download"], ["email", "mail"], ["im", "user"],
            ["call", "user"], ["network", "web"]].find(([start]) => category.startsWith(start));
        return found?.[1] ?? "notifications";
    }

    // "now", then how long ago, for one that waited behind something
    function when(note: Notification): string {
        const minutes = Math.floor((Date.now() - (Notifications.times[note?.id] ?? Date.now())) / 60000);
        return minutes < 1 ? "Now" : minutes < 60 ? `${minutes} min` : `${Math.floor(minutes / 60)} h`;
    }

    // Quickshell keeps the name on the bus until Pole ends: turned off while running, the
    // notifications go on to the list, quietly, and none is lost
    function claim(): void {
        if (on && !Notifications.claimed)
            Notifications.claim();
    }

    onOnChanged: claim()

    // a transient one leaves for good once the island has shown it and closed
    Timer {
        id: gone
        interval: 1000
        onTriggered: Notifications.here.filter(n => n.transient && !Moments.list.some(m => m.what === n)).forEach(n => n.expire())
    }
    Connections {
        target: Moments
        function onListChanged(): void { gone.restart(); }
    }
    Connections {
        target: Bus
        function onReadyChanged(): void { root.claim(); }
    }
    Connections {
        target: Notifications

        // the program that had the place left
        function onOwnerChanged(): void { root.claim(); }

        // One place per app: a newer one takes the place of the one still waiting.
        function onArrived(note: Notification): void {
            if (note.lastGeneration)
                return; // kept through a reload, and already seen
            if (note.transient)
                gone.restart();
            if (Config.now.quietApps.includes(Notifications.app(note)))
                return;
            if (Config.now.quiet && note.urgency !== NotificationUrgency.Critical)
                return;
            const app = "note " + Notifications.app(note);
            // not under the pointer, or while you answer it
            const busy = Moments.pinned && Moments.shown.some(m => m.key === app && m.id !== note.id);
            Moments.show({ key: busy ? `${app} ${note.id}` : app, kind: "notification",
                what: note, id: note.id, hold: Options.closeAfter, silent: silent(note) });
        }
        function onHereChanged(): void {
            const here = Notifications.here;
            for (const m of Moments.list.filter(m => m.kind === "notification" && !here.includes(m.what)))
                Moments.end(m.key);
        }
    }
}

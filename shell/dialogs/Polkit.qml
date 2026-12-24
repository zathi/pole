import QtQuick
import Quickshell
import qs
import qs.dialogs

// Something needs an administrator. The password goes from the field to polkit's
// own helper, which checks it: Pole keeps it nowhere and writes it nowhere.
Scope {
    id: root

    required property var flow // Quickshell's AuthFlow, or null

    // what the island says; it stays while the dialog folds, when flow is gone
    property var ask: ({ name: "", text: "", whole: "", action: "", who: "", odd: false })
    property int turn: 0 // one more for each request
    property bool checking: false
    property string problem
    readonly property string prompt: flow?.isResponseRequired ? flow.inputPrompt : ""
    readonly property bool visible: flow?.responseVisible ?? false // an answer that is no secret
    // PAM only says so in words
    readonly property bool finger: /finger/i.test(flow?.supplementaryMessage ?? "") && !flow.supplementaryIsError

    property bool choosing: false
    property int silent: 0

    // pkexec says which program, and what it was given
    function pathIn(message: string): string {
        return message.match(/[`'"“‘«](\/[^\s`'"”’»]+)/)?.[1] ?? "";
    }
    // Where only an administrator puts programs. From any other place, the whole path is said.
    function usual(path: string): bool {
        return /^\/(run\/current-system|run\/wrappers|nix\/store)\//.test(path);
    }
    // What may not be left for you to look for. In doubt, it is.
    function odd(flow: var): bool {
        const path = pathIn(flow.message), pkexec = flow.actionId === "org.freedesktop.policykit.exec";
        return (path === "" ? pkexec : !usual(path))
            || pkexec && / \.\.\. |\/\.\.\//.test(flow.message) // pkexec shortens a long command itself; and a path may lead out of its folder
            || /[\u0000-\u001f\u007f-\u009f\u00ad\u061c\u200b-\u200f\u2028-\u202e\u2060-\u206f\ufeff]/.test(flow.message); // reads as something else
    }
    // One sentence. Only pkexec's own words are made shorter, and only as we know them.
    function said(flow: var): string {
        const command = flow.actionId !== "org.freedesktop.policykit.exec" ? undefined
            : flow.message.match(/^Authentication is needed to run `(\/[\s\S]*)' as the super user$/)?.[1];
        if (command === undefined)
            return flow.message;
        const given = command.replace(/^\S+\s?/, "");
        return given === "" ? "Runs as administrator" : `Runs “${given}” as administrator`;
    }
    // the program is named first
    function named(flow: var): string {
        const path = pathIn(flow.message);
        if (path)
            return path.split("/").pop();
        if (/^org\.freedesktop\.[a-z]+1\./.test(flow.actionId))
            return "systemd";
        return flow.actionId.split(".")[2]?.replace(/\d+$/, "") || flow.actionId;
    }

    function begin(): void {
        checking = false;
        problem = "";
        silent = 0;
        // your own password when it is enough, not the first administrator's
        const mine = Array.from(flow.identities).find(i => !i.isGroup && i.string === Quickshell.env("USER"));
        if (mine && mine !== flow.selectedIdentity) {
            choosing = true; // Quickshell calls the change a failure
            flow.selectedIdentity = mine;
            choosing = false;
        }
        ask = { name: named(flow), text: said(flow), whole: flow.message, action: flow.actionId,
            who: flow.selectedIdentity?.string ?? "", odd: odd(flow) };
        turn++;
    }
    function answer(text: string): void {
        if (!flow?.isResponseRequired)
            return;
        problem = "";
        checking = true;
        silent = 0;
        flow.submit(text);
    }
    function cancel(): void {
        flow?.cancelAuthenticationRequest();
    }

    onFlowChanged: if (flow) begin()

    Connections {
        target: root.flow

        function onIsResponseRequiredChanged(): void {
            if (root.flow?.isResponseRequired)
                root.checking = false;
        }
        function onAuthenticationFailed(): void {
            if (root.choosing)
                return;
            // Quickshell starts over by itself. A helper that fails before it asks
            // for anything would do so for ever.
            if (!root.checking && ++root.silent >= Spec.silent) {
                console.warn("polkit's helper does not work, so nothing can be allowed");
                Qt.callLater(root.cancel);
                return;
            }
            if (!root.checking)
                return;
            root.checking = false;
            root.problem = root.flow.supplementaryIsError && root.flow.supplementaryMessage.trim()
                || "Wrong password, try again";
            flash.restart();
        }
    }
    Timer {
        id: flash
        interval: Spec.flash
    }

    Asking {
        id: guest
        name: "polkit"
        open: root.flow !== null
        dims: Spec.dims
        holds: true
        flag: flash.running ? "critical" : ""
        onDismissed: root.cancel()
        content: PolkitView {
            polkit: root
            onImplicitHeightChanged: guest.fit(implicitHeight)
            Component.onCompleted: guest.fit(implicitHeight)
        }
    }
}

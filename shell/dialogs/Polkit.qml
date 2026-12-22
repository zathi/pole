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
    property var ask: ({ name: "", text: "", action: "", who: "" })
    property int turn: 0 // one more for each request
    property bool checking: false
    property string problem
    readonly property string prompt: flow?.isResponseRequired ? flow.inputPrompt : ""
    readonly property bool visible: flow?.responseVisible ?? false // an answer that is no secret
    // PAM only says so in words
    readonly property bool finger: /finger/i.test(flow?.supplementaryMessage ?? "") && !flow.supplementaryIsError

    property bool choosing: false
    property int silent: 0

    // the program is named first
    function named(flow: var): string {
        const path = flow.message.match(/[`'"“‘«](\/[^\s`'"”’»]+)/)?.[1]; // pkexec says which one, and what it was given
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
        turn++;
        // your own password when it is enough, not the first administrator's
        const mine = Array.from(flow.identities).find(i => !i.isGroup && i.string === Quickshell.env("USER"));
        if (mine && mine !== flow.selectedIdentity) {
            choosing = true; // Quickshell calls the change a failure
            flow.selectedIdentity = mine;
            choosing = false;
        }
        ask = { name: named(flow), text: flow.message, action: flow.actionId, who: flow.selectedIdentity?.string ?? "" };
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
                || "wrong password, try again";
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

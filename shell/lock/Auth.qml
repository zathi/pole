import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs.kit
import qs.lock

// Checks the password and runs the five lamps. The lamps set the pace: PAM's
// answer waits for the last one, right or wrong.
Scope {
    id: root

    property string config: "login" // always there on NixOS and Arch
    property string configDirectory: "/etc/pam.d"
    readonly property bool ready: file.loaded // without its file nobody could unlock

    property string typed
    property int shown: 0 // how many dots stay while it checks
    property bool checking: false
    property bool open: false // the password was right
    property int lit: 0
    property int tries: 0
    property string problem
    property string question // PAM asks for something after the password

    property bool answered: false // the typed text went to PAM
    property bool lampsDone: false
    property int result: -1

    signal refused

    function reset(): void {
        if (pam.active)
            pam.abort();
        typed = problem = question = "";
        shown = lit = tries = 0;
        checking = open = answered = lampsDone = false;
        result = -1;
    }

    function submit(): void {
        if (checking || open)
            return;
        if (question !== "") {
            question = "";
            checking = true;
            reply();
            return;
        }
        problem = "";
        shown = typed.length;
        answered = lampsDone = false;
        result = -1;
        checking = true;
        if (Motion.reduced && typed !== "") {
            lit = Spec.lamps;
            lampsDone = true;
        }
        if (!pam.start())
            finish(PamResult.Error);
    }

    function reply(): void {
        answered = true;
        shown = typed.length;
        pam.respond(typed);
        typed = "";
    }

    // PAM wants an answer: the password first, then whatever else it asks
    function ask(): void {
        if (!answered && typed !== "") {
            reply();
        } else if (!answered) {
            // enter on an empty field, on an account that does have a password
            checking = false;
            lit = 0;
            pam.abort();
        } else {
            question = pam.message;
            checking = false;
        }
    }

    function finish(answer: int): void {
        if (!checking)
            return;
        result = answer;
        settle();
    }

    function settle(): void {
        // an account without a password has nothing to wait for
        if (!checking || result < 0 || (!lampsDone && shown > 0))
            return;
        checking = false;
        lit = 0;
        if (result === PamResult.Success) {
            open = true;
            return;
        }
        tries++;
        const said = pam.message.trim();
        problem = result === PamResult.Error ? "the password could not be checked"
            : tries >= Spec.tries && pam.messageIsError && said !== "" ? said
            : "wrong password, try again";
        refused();
    }

    FileView {
        id: file
        path: root.configDirectory + "/" + root.config
        blockLoading: true
        printErrors: false
    }

    PamContext {
        id: pam
        config: root.config
        configDirectory: root.configDirectory
        onPamMessage: if (responseRequired) root.ask()
        onCompleted: result => root.finish(result)
    }

    Timer {
        interval: Spec.lampPace
        running: root.checking && root.shown > 0 && !root.lampsDone
        repeat: true
        onTriggered: {
            if (root.lit < Spec.lamps)
                root.lit++;
            else {
                root.lampsDone = true;
                root.settle();
            }
        }
    }
}

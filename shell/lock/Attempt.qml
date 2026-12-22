import QtQuick
import Quickshell
import qs.kit
import qs.lock

// One password at a time, and the five lamps. The lamps set the pace: the answer
// waits for the last one, right or wrong. Who checks it is the lock's Auth (PAM) or
// the login's SignIn (greetd): they write begin, send and stop, and call ask and
// finish. The password is only ever here, in memory, until it is sent.
Scope {
    id: root

    enum Answer { None = -1, Right, Wrong, Broken }

    property string typed
    property int shown: 0 // how many dots stay while it checks
    property bool checking: false
    property bool open: false // the password was right
    property int lit: 0
    property int tries: 0
    property string problem
    property string question // something is asked after the password
    property string said // the reason of the one who checks, when it gives one

    property bool answered: false // the typed text was sent
    property bool lampsDone: false
    property int result: Attempt.None

    signal refused

    function begin(): bool { return false; }
    function send(text: string): void {}
    function stop(): void {}

    function reset(): void {
        stop();
        typed = problem = question = said = "";
        shown = lit = tries = 0;
        checking = open = answered = lampsDone = false;
        result = Attempt.None;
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
        problem = said = "";
        shown = typed.length;
        answered = lampsDone = false;
        result = Attempt.None;
        checking = true;
        if (Motion.reduced && typed !== "") {
            lit = Spec.lamps;
            lampsDone = true;
        }
        if (!begin())
            finish(Attempt.Broken);
    }

    function reply(): void {
        const text = typed;
        answered = true;
        shown = text.length;
        typed = "";
        send(text);
    }

    // An answer is wanted: the password first, then whatever else is asked
    function ask(what: string): void {
        if (!checking)
            return;
        if (!answered && typed !== "") {
            reply();
        } else if (!answered) {
            // enter on an empty field, on an account that does have a password
            checking = false;
            lit = 0;
            stop();
        } else {
            question = what;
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
        if (!checking || result === Attempt.None || (!lampsDone && shown > 0))
            return;
        checking = false;
        lit = 0;
        if (result === Attempt.Right) {
            open = true;
            return;
        }
        tries++;
        problem = result === Attempt.Broken ? "the password could not be checked"
            : tries >= Spec.tries && said !== "" ? said
            : "wrong password, try again";
        refused();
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

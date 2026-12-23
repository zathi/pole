import QtQuick
import Quickshell.Services.Greetd
import qs.lock

// The login's password, checked by greetd for the account that is selected.
Attempt {
    id: root

    required property string user

    // greetd let us in, but the desktop did not start
    function fell(why: string): void {
        console.warn("greetd:", why);
        open = checking = false;
        lit = 0;
        problem = "The session could not start";
    }

    function begin(): bool {
        if (!Greetd.available || user === "")
            return false;
        Greetd.createSession(user);
        return true;
    }
    function send(text: string): void {
        Greetd.respond(text);
    }
    function stop(): void {
        if (Greetd.state === GreetdState.Authenticating || Greetd.state === GreetdState.ReadyToLaunch)
            Greetd.cancelSession();
    }

    Connections {
        target: Greetd

        function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool): void {
            if (responseRequired)
                root.ask(message);
            else if (error)
                root.said = message.trim();
        }
        function onAuthFailure(message: string): void {
            root.finish(Attempt.Wrong);
        }
        function onReadyToLaunch(): void {
            root.finish(Attempt.Right);
        }
        function onError(error: string): void {
            if (root.open)
                root.fell(error);
            else
                root.finish(Attempt.Broken);
        }
    }
}

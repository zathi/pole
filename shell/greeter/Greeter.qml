import QtQuick
import Quickshell
import Quickshell.Services.Greetd
import Quickshell.Wayland
import qs
import qs.kit
import qs.lock
import qs.greeter

// The login: the lock's screen, for whoever comes in. It runs before any session, as
// a user of its own that can read nobody's files.
Scope {
    id: root

    property alias auth: auth

    // ← → account, tab session. The arrows have nothing else to do: there is no text
    // to move in.
    function press(event: var): bool {
        const by = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1 : 0;
        if (auth.checking || auth.open)
            return false;
        if (by !== 0 && Accounts.names.length > 1) {
            Accounts.turn(by);
            return true;
        }
        if (event.key === Qt.Key_Tab && Sessions.list.length > 1) {
            Sessions.next();
            return true;
        }
        return false;
    }

    Look { user: Accounts.current }
    SignIn {
        id: auth
        user: Accounts.current
        onOpenChanged: if (open) go.start()
    }
    Connections { // what was typed was for someone else
        target: Accounts
        function onCurrentChanged(): void {
            auth.reset();
            Sessions.chosen = "";
        }
    }
    Timer { // the lamps are seen going out
        id: go
        interval: Motion.delay
        onTriggered: {
            const session = Sessions.current;
            if (!session) {
                auth.stop();
                auth.fell("No session is installed");
                return;
            }
            Kept.keep(Accounts.current, session.id);
            Greetd.launch(session.command, ["XDG_SESSION_TYPE=wayland", `XDG_SESSION_DESKTOP=${session.id}`,
                `XDG_CURRENT_DESKTOP=${session.desktop || session.id}`], true);
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window

            required property ShellScreen modelData
            property bool locks: true

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Dark.bgGround
            WlrLayershell.namespace: "pole-greeter"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            LockScreen {
                anchors.fill: parent
                auth: root.auth
                output: window.modelData.name
                who: Accounts.current
                verb: "Sign in"
                accounts: Accounts.names.length > 1 ? garage : null
                session: Sessions.list.length > 1 ? Sessions.current.name : ""
                first: root.press
                greets: true
            }
        }
    }
    Component {
        id: garage
        Garage {}
    }
    Component.onCompleted: {
        Wall.look();
        Caps.look();
    }
}

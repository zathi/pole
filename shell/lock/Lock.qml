import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.kit
import qs.services
import qs.greeter as Login
import qs.lock

// The lock and standby. The compositor keeps the desktop hidden while it is
// locked, even with no shell running, so a Pole that starts and finds its session
// locked puts the lock back.
Scope {
    id: root

    property alias auth: auth
    readonly property alias standby: standby
    readonly property alias locked: session.locked
    readonly property alias secure: session.secure // the compositor says every screen is covered

    // "" or why it stayed open
    function lock(): string {
        if (session.locked)
            return "";
        if (!auth.ready)
            return `not locked: ${auth.configDirectory}/${auth.config} is missing, so no password could open it`;
        cover();
        return "";
    }
    function cover(): void {
        auth.reset();
        Caps.look();
        note();
        session.locked = true;
    }
    // Which session is locked and how many notifications wait, never what they say.
    // The runtime directory is memory, not disk.
    function note(): void {
        mark.setText(`${mark.ours}\n${Now.waiting}`);
    }
    function unlock(): void {
        session.locked = false;
        follow(); // Quickshell 0.3.2 does not tell when it unlocks itself
    }
    function follow(): void {
        Shared.locked = session.locked;
        // Quickshell 0.3.2 dies when it reloads while locked. The screen stays
        // locked then, but wait for the unlock instead.
        Quickshell.watchFiles = !session.locked;
        if (!session.locked) {
            auth.reset();
            mark.setText("");
            Now.kept = 0;
        }
    }

    Binding {
        target: Look
        property: "lockFollows"
        value: Options.followsTheme
    }
    Auth {
        id: auth
        onOpenChanged: if (open) leave.start()
        property int seen: 0
        onLitChanged: { // all at once with reduced motion, and then one sound
            if (lit > seen)
                Chimes.play("lamp");
            seen = lit;
        }
    }
    Timer { // the lamps are seen going out
        id: leave
        interval: Motion.delay
        onTriggered: {
            Chimes.play("unlocked");
            way.go();
            root.unlock();
        }
    }
    Leave {
        id: way
        auth: auth
        wanted: session.locked && (auth.checking || auth.open)
    }

    WlSessionLock {
        id: session
        onLockedChanged: root.follow()

        WlSessionLockSurface {
            id: surface
            color: Dark.bgGround

            LockScreen {
                anchors.fill: parent
                auth: root.auth
                output: surface.screen?.name ?? ""
                asleep: standby.on
            }
        }
    }

    // for the next Pole, if this one is killed
    FileView {
        id: mark
        readonly property string ours: Quickshell.env("NIRI_SOCKET") ?? Quickshell.env("WAYLAND_DISPLAY") ?? ""
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/pole-locked"
        blockLoading: true
        blockWrites: true
        printErrors: false
    }
    // Never asks whether it can be opened: a session that was locked stays locked.
    Component.onCompleted: {
        Wall.look();
        const [where, waiting] = mark.text().split("\n");
        if (mark.ours === "" || where !== mark.ours)
            return;
        Now.kept = parseInt(waiting) || 0;
        cover();
    }
    Connections {
        target: Now
        function onWaitingChanged(): void {
            if (session.locked)
                root.note();
        }
    }

    Login.Share {}
    Standby {
        id: standby
        locked: session.secure
    }
    Away {
        locked: Shared.locked // the session's own does not tell when it opens: see follow()
        busy: standby.busy
        fullscreen: standby.fullscreen
    }
    Idle {
        on: Options.proven
        minutes: Options.lockAfter
        onIsChanged: if (is) root.lock()
    }
    Logind {
        id: logind
        hold: Options.proven && Options.lockOnSuspend
        onLock: root.lock()
        onUnlock: if (!Options.proven) root.unlock()
        onSleeping: {
            if (hold)
                root.lock();
            if (!session.locked || session.secure)
                release();
        }
    }
    Connections { // the power menu
        target: Shared
        function onLockNow(): void { root.lock(); }
    }
    Connections {
        target: session
        function onSecureChanged(): void {
            if (session.secure)
                logind.release();
        }
    }

    IpcHandler {
        target: "lock"

        function run(): string {
            return root.lock();
        }
    }
}

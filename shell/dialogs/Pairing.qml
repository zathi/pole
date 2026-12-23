import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.dialogs

// A device wants to pair. pole-pairing speaks to BlueZ, one line for each
// question (native/dialogs/pairing.c).
Scope {
    id: root

    property bool on: false // this Pole may answer for the computer

    property bool asking: false
    property string kind // "confirm", "allow", "show" or "type"
    property string path // the device, on D-Bus
    property string code
    property int turn: 0
    readonly property var device: Bluetooth.devices.find(d => d.dbusPath === path) ?? null
    property string name // stays while the dialog folds

    function hear(line: string): void {
        const [what, device, code] = line.split(" ");
        if (what === "over") {
            if (kind !== "show")
                asking = false;
            return;
        }
        // the same code again, for each digit typed on the device
        const again = asking && what === "show" && kind === "show" && path === device && root.code === code;
        kind = what;
        path = device;
        root.code = code ?? "";
        name = root.device?.name || "A device";
        asking = true;
        if (!again)
            turn++;
    }
    function answer(yes: bool, code: string): void {
        if (!asking)
            return;
        asking = false;
        if (kind === "show") {
            if (!yes)
                device?.cancelPair();
            return;
        }
        helper.write(!yes ? "no\n" : code !== "" ? `yes ${code}\n` : "yes\n");
        // what you let in once may come back by itself
        if (yes && device)
            device.trusted = true;
    }

    // the code on the screen has done its work
    Connections {
        target: root.device
        function onPairedChanged(): void { root.typed(); }
        function onPairingChanged(): void { root.typed(); }
    }
    function typed(): void {
        if (kind === "show" && (device?.paired || !device?.pairing))
            asking = false;
    }

    Tied {
        id: helper
        program: ["pole-pairing"]
        running: root.on && Bluetooth.available
        stdinEnabled: true
        stdout: SplitParser { onRead: line => root.hear(line) }
        onExited: root.asking = false
    }
    Timer {
        id: patience
        interval: Spec.patience
        running: root.asking
        onTriggered: root.answer(false, "")
    }
    onTurnChanged: if (asking) patience.restart()

    Asking {
        id: guest
        name: "pairing"
        open: root.asking
        flag: "ask"
        onDismissed: root.answer(false, "")
        content: PairingView {
            pairing: root
            onImplicitHeightChanged: guest.fit(implicitHeight)
            Component.onCompleted: guest.fit(implicitHeight)
        }
    }
}

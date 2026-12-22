import QtQuick
import Quickshell
import qs
import qs.kit
import qs.dialogs

// A question from the system: the island grows to hold it, as high as what it says.
Guest {
    id: root

    property bool open: false
    property string flag: "" // the rim: "ask" or "critical"

    // each view says how high it is
    function fit(tall: real): void {
        if (tall > 0)
            height = tall;
    }

    onOpenChanged: open ? Shared.lend(root) : Shared.takeBack(root)
    width: Spec.width
    radius: Spec.radius
}

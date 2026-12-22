            const to = page || "space";
            if (Shared.open === "island" && Shared.page.split("/")[0] === to)
                Shared.hide("island");
            else
                Shared.show("island", to);
            return "";import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.island

// The island: one on every screen, and the strip it keeps free at the top.
Scope {
    Component.onCompleted: Notes.on = Levels.on = Listening.on = true

    // what you opened comes first: moments wait until it closes
    Binding {
        target: Moments
        property: "held"
        value: Shared.open === "island" || Shared.guest !== null
    }

    Variants {
        model: Quickshell.screens
        IslandWindow {}
    }

    // Windows start below the top strip. The island itself is not in it: it
    // reaches a little further down.
    Variants {
        model: Options.reserves ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData

            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 1
            exclusiveZone: Math.round(Spec.reserve * Math.min(modelData.width, modelData.height) / Spec.tall)
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "pole-top"
            WlrLayershell.layer: WlrLayer.Bottom
        }
    }

    IpcHandler {
        target: "island"

        // space, music or calendar; nothing is space. The page that is open closes.
        function open(page: string): string {
            const pages = ["space", "music", "calendar"];
            if (page !== "" && !pages.includes(page))
                return "the pages are " + pages.join(", ");
            Shared.show("island", page || "space");
            return "";
        }
    }
    IpcHandler {
        target: "music"

        function open(): void { Shared.show("island", "music"); }
    }

    // proposed: the design lists no call for the volume and brightness keys
    IpcHandler {
        target: "volume"

        function up(): void { Levels.volume(true, false); }
        function down(): void { Levels.volume(false, false); }
        function mute(): void { Levels.mute(); }
    }
    IpcHandler {
        target: "brightness"

        function up(): void { Levels.brightness(true, false); }
        function down(): void { Levels.brightness(false, false); }
    }
}

import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.services
import qs.stage
import qs.center

// The pieces of the panel, placed by the layout you chose. A list opens over the large
// ones, and its page is Shared.page, so that anything can open the panel there.
Act {
    id: root

    readonly property var plan: Spec.layouts[Config.now.panelLayout] ?? Spec.layouts.mosaic
    property string page
    // the mosaic has every notification in view already
    readonly property bool listed: ["sound", "wi-fi", "bluetooth"].includes(page) || page === "notifications" && plan !== Spec.layouts.mosaic
    property string opener // the page whose arrow had the keyboard

    // where each tile goes; not those a list is over
    readonly property var places: {
        const all = {}, none = ["part", "hides", ...(listed ? plan.hides : []), ...(Backlight.available ? ["alone"] : ["volume", "brightness"])];
        for (const key in plan)
            if (Array.isArray(plan[key]) && !none.includes(key))
                all[key] = plan[key];
        if (listed)
            all.part = plan.part;
        return all;
    }
    rects: Object.keys(places).map(key => {
        const [x, y, width, height] = places[key];
        return { key, x, y, width, height };
    })
    hint: "Type to search"

    function toggle(to: string): void {
        Shared.page = page === to ? "" : to;
    }
    function back(): void {
        const arrow = { "sound": sound.visible ? sound.arrow : levels.arrow, "wi-fi": network.arrow,
            "bluetooth": bluetooth.arrow, "notifications": quiet.arrow }[page];
        Shared.page = "";
        arrow?.forceActiveFocus();
    }
    onListedChanged: if (listed && Modality.keys) Qt.callLater(part.take)

    signal typed(string letter) // on a button, where it means the search
    Keys.onPressed: event => {
        const plain = !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier));
        event.accepted = plain && event.text.trim() !== "" && event.text >= " " && event.text !== "\x7f";
        if (event.accepted)
            typed(event.text);
    }

    width: plan.width
    height: plan.height

    // In the order Tab goes: along the rows, from the top.
    Part {
        id: part
        act: root
        key: "part"
        page: root.page
        onBack: root.back()
        onUsed: root.done()
    }
    Clock { act: root; key: "time" }
    Cover { act: root; key: "cover" }
    Day { act: root; key: "day" }
    Bell {
        act: root
        key: "notes"
        place: root.plan === Spec.layouts.mosaic ? root.places.notes : undefined
        onUsed: root.done()
    }
    Levels {
        id: sound
        act: root
        key: Backlight.available ? "volume" : "alone"
        brightness: false
        onAsked: root.toggle("sound")
    }
    Levels {
        act: root
        key: "brightness"
        volume: false
    }
    Switch {
        id: network
        act: root
        key: "network"
        icon: Network.hasWifi ? "wifi" : "web"
        name: Network.hasWifi ? "Wi-Fi" : "Network"
        text: !Network.available ? "No network" : Network.hasWifi && !Network.wifiOn && !Network.wired ? "Wi-Fi off"
            : Network.connected && Privacy.hides("networks") ? "Connected" : Network.name || "Not connected"
        on: Network.hasWifi ? Network.wifiOn : Network.connected
        usable: Network.available
        fixed: !Network.hasWifi
        listed: Network.hasWifi
        listName: "Choose the network"
        onTurned: Network.setWifi(!Network.wifiOn)
        onAsked: root.toggle("wi-fi")
    }
    Switch {
        id: bluetooth
        act: root
        key: "bluetooth"
        icon: "bluetooth"
        name: "Bluetooth"
        text: !Bluetooth.available ? "No Bluetooth" : !Bluetooth.on ? "Bluetooth off"
            : Bluetooth.mine.filter(d => d.connected).map(d => d.name).join(", ") || "Bluetooth"
        on: Bluetooth.on
        usable: Bluetooth.available && !Bluetooth.blocked
        listed: Bluetooth.available
        listName: "Choose the device"
        onTurned: Bluetooth.set(!Bluetooth.on)
        onAsked: root.toggle("bluetooth")
    }
    Switch {
        id: quiet
        act: root
        key: "quiet"
        icon: "notifications"
        name: "Quiet"
        text: Config.now.quiet ? "Quiet" : "Quiet off"
        on: Config.now.quiet
        listed: root.plan !== Spec.layouts.mosaic
        listName: "Open notifications"
        onTurned: Config.set("quiet", !Config.now.quiet)
        onAsked: root.toggle("notifications")
    }
    Switch {
        act: root
        key: "night"
        icon: "nightLight"
        name: "Night light"
        text: Config.now.nightLight ? "Night light" : "Night off"
        on: Config.now.nightLight
        onTurned: Config.set("nightLight", !Config.now.nightLight)
    }
    Levels {
        id: levels
        act: root
        key: "levels"
        onAsked: root.toggle("sound")
    }
    Bell {
        act: root
        key: "notes"
        place: root.plan === Spec.layouts.mosaic ? undefined : root.places.notes
        onUsed: root.done()
    }
}

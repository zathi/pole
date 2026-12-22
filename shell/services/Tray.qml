pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// Background apps, through the tray protocol (SNI).
Singleton {
    readonly property bool available: Bus.sessionOwner("org.kde.StatusNotifierWatcher") !== 0
    readonly property string why: available ? "" : "background apps cannot be seen"

    readonly property var items: [...SystemTray.items.values].sort((a, b) => a.id.localeCompare(b.id))

    // needs attention, active or passive
    function state(item: SystemTrayItem): string {
        return item.status === Status.NeedsAttention ? "attention" : item.status === Status.Active ? "active" : "passive";
    }
    function label(item: SystemTrayItem): string {
        return item.tooltipTitle || item.title || item.id;
    }
}

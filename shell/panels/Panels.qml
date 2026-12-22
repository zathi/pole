import Quickshell
import Quickshell.Io
import qs

// Quick settings, notifications, calendar and power come in Phase 5, the Desktop
// thread. The background apps panel is in qs.pills, with the pill it belongs to.
Scope {
    id: root

    readonly property list<string> names: ["background apps"] // the ones that exist so far

    IpcHandler {
        target: "panels"

        function toggle(name: string): string {
            if (!root.names.includes(name))
                return "no panel with that name: " + root.names.join(", ");
            Shared.toggle(name);
            return name;
        }
    }
}

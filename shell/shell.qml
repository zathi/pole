import Quickshell
import Quickshell.Io
import qs.debug
import qs.gallery
import qs.services

ShellRoot {
    Gallery {}
    Debug {}

    IpcHandler {
        target: "test"

        function ping(): string {
            return "pong";
        }
    }

    IpcHandler {
        target: "transfers"

        function report(id: string, name: string, done: real, total: real): void {
            Transfers.report(id, name, done, total);
        }

        function finish(id: string): string {
            return Transfers.finish(id) ? id : "nothing is running with that id";
        }
    }
}

import Quickshell
import Quickshell.Io
import qs.gallery

ShellRoot {
    Gallery {}

    IpcHandler {
        target: "test"

        function ping(): string {
            return "pong";
        }
    }
}

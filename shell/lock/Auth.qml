import QtQuick
import Quickshell.Io
import Quickshell.Services.Pam
import qs.lock

// The lock's password, checked by PAM.
Attempt {
    id: root

    property string config: "login" // always there on NixOS and Arch
    property string configDirectory: "/etc/pam.d"
    readonly property bool ready: file.loaded // without its file nobody could unlock

    function begin(): bool {
        return pam.start();
    }
    function send(text: string): void {
        pam.respond(text);
    }
    function stop(): void {
        if (pam.active)
            pam.abort();
    }

    FileView {
        id: file
        path: root.configDirectory + "/" + root.config
        blockLoading: true
        printErrors: false
    }

    PamContext {
        id: pam
        config: root.config
        configDirectory: root.configDirectory
        onPamMessage: if (responseRequired) root.ask(message)
        onCompleted: result => {
            root.said = messageIsError ? message.trim() : "";
            root.finish(result === PamResult.Success ? Attempt.Right : result === PamResult.Error ? Attempt.Broken : Attempt.Wrong);
        }
    }
}

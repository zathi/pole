import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

// livery's typefaces, for Pole only: the package brings the files in shell/fonts.
// Run from the repo there is no such folder, and the system's own Geist is used.
Scope {
    FolderListModel {
        id: files
        folder: "file://" + Quickshell.shellPath("fonts")
        nameFilters: ["*.otf"]
        showDirs: false
    }

    Instantiator {
        model: files
        delegate: FontLoader {
            required property url fileUrl
            source: fileUrl
        }
    }
}

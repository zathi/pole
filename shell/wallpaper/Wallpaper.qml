import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.wallpaper

// One image behind the windows, the same on every screen. With no image there is
// only the ground.
Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window

            required property ShellScreen modelData

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: Livery.bgGround
            mask: Region {} // clicks go on to the compositor
            WlrLayershell.namespace: "pole-wallpaper"
            WlrLayershell.layer: WlrLayer.Background

            Image {
                anchors.fill: parent
                source: Library.current === "" ? "" : "file://" + Library.current.split("/").map(encodeURIComponent).join("/")
                // no bigger in memory than the screen needs
                sourceSize: Qt.size(width * window.devicePixelRatio, height * window.devicePixelRatio)
                fillMode: Image.PreserveAspectCrop
                autoTransform: true
                asynchronous: true
                retainWhileLoading: true
            }
        }
    }

    Binding {
        target: Shared
        property: "wallpapers"
        value: Library.images
    }
    Binding {
        target: Shared
        property: "wallpaper"
        value: Library.current
    }
    Connections {
        target: Shared
        function onSetWallpaper(path: string): void {
            Library.choose(path);
        }
    }

    IpcHandler {
        target: "wallpaper"

        // each says which one is showing, or why nothing changed
        function set(name: string): string {
            const path = Library.find(name);
            if (path === "")
                return `there is no image called "${name}" in ${Options.folder}`;
            Library.choose(path);
            return current();
        }
        function next(): string {
            Library.turn(1);
            return current();
        }
        function previous(): string {
            Library.turn(-1);
            return current();
        }
        function current(): string {
            return Library.current === "" ? `no images in ${Options.folder}` : Library.nameOf(Library.current);
        }
        function list(): string {
            return Library.images.map(Library.nameOf).join("\n");
        }
    }
}

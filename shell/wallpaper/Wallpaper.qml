import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.kit
import qs.pills as Pills
import qs.wallpaper

// The image behind the windows, the same on every screen but for those with one of
// their own. With no image there is only the ground.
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

            Picture {
                id: picture

                // while the panel or the launcher is open on this screen it steps back
                readonly property bool back: ["mod", "launcher"].includes(Shared.open) && Shared.output === window.modelData.name
                    && path !== "" && !Motion.reduced && !Pills.Fullscreen.on(window.modelData.name)

                anchors.fill: parent
                onBackChanged: {
                    moving.stop();
                    // after a choice it waits for what was not chosen to leave
                    pause.duration = Motion.ms(!back && Shared.chosen ? Spec.lead : 0);
                    step.to = back ? Spec.wallpaperBack : 1;
                    moving.start();
                }
                SequentialAnimation {
                    id: moving
                    PauseAnimation { id: pause }
                    Morph { id: step; target: picture; property: "scale"; duration: Motion.ms(Spec.full) }
                }
                path: Library.on(window.modelData.name)
                fit: Options.fit
                change: Options.change
                density: window.devicePixelRatio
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
    Binding {
        target: Shared
        property: "lockWallpaper"
        value: Library.locked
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

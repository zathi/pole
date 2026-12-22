import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit

// Every part of the kit in every state, to hold against livery's boards.
Scope {
    id: root

    property alias open: kept.open

    // stays open when an edit reloads the shell
    PersistentProperties {
        id: kept
        property bool open: false
        reloadableId: "gallery"
    }

    IpcHandler {
        target: "gallery"

        function toggle(): void {
            root.open = !root.open;
        }

        function theme(name: string): string {
            if (!Livery.themes.includes(name))
                return "themes: " + Livery.themes.join(", ");
            Livery.theme = name;
            return name;
        }

        function reduced(on: bool): void {
            Motion.forceReduced = on;
        }

        // the page as a picture, without capturing the screen
        function shot(path: string): string {
            if (!loader.item)
                return "open the gallery first";
            loader.item.shot(path);
            return path;
        }
    }

    LazyLoader {
        id: loader
        active: root.open

        FloatingWindow {
            function shot(path: string): void {
                page.grabToImage(image => image.saveToFile(path));
            }

            title: "pole gallery"
            implicitWidth: 1240
            implicitHeight: 860
            color: Livery.bgGround
            onVisibleChanged: if (!visible) root.open = false

            Flickable {
                anchors.fill: parent
                contentWidth: width
                contentHeight: page.height
                boundsBehavior: Flickable.StopAtBounds

                Shapes {
                    id: page
                    width: parent.width
                    focus: true
                    onClosed: root.open = false
                }
            }
        }
    }
}

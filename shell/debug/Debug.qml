import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit

// Every service as it is right now, with its controls. A tool, not a surface of
// the product: no board draws it.
Scope {
    id: root

    property alias open: kept.open

    // stays open when an edit reloads the shell
    PersistentProperties {
        id: kept
        property bool open: false
        reloadableId: "debug"
    }

    IpcHandler {
        target: "debug"

        function toggle(): void {
            root.open = !root.open;
        }

        // the same as text, for a terminal: one line per value
        function dump(): string {
            return loader.item?.dump() ?? "open the panel first";
        }

        // the panel as a picture, without capturing the screen
        function shot(path: string): string {
            loader.item?.shot(path);
            return loader.item ? path : "open the panel first";
        }
    }

    LazyLoader {
        id: loader
        active: root.open

        FloatingWindow {
            function shot(path: string): void {
                page.grabToImage(image => image.saveToFile(path));
            }
            function dump(): string {
                return services.dump();
            }

            title: "Pole debug"
            implicitWidth: 1240
            implicitHeight: 860
            color: Livery.bgGround
            onVisibleChanged: if (!visible) root.open = false

            Item {
                anchors.fill: parent
                focus: true
                Keys.onPressed: event => {
                    Modality.keys = true;
                    if (event.key !== Qt.Key_Escape)
                        return;
                    root.open = false;
                    event.accepted = true;
                }

                ScrollArea {
                    anchors.fill: parent
                    contentHeight: page.height

                    Rectangle {
                        id: page
                        width: parent.width
                        height: services.implicitHeight
                        color: Livery.bgGround

                        Services {
                            id: services
                            width: parent.width
                        }
                    }
                }
            }
        }
    }
}

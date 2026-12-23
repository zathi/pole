import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit

// Every part of the kit in every state, to hold against livery's boards.
Scope {
    id: root

    property alias open: kept.open

    // stays open, on its page, when an edit reloads the shell
    PersistentProperties {
        id: kept
        property bool open: false
        property int page: 0
        reloadableId: "gallery"
    }

    IpcHandler {
        target: "gallery"

        function toggle(): void {
            root.open = !root.open;
        }

        function page(name: string): string {
            const at = pages.names.indexOf(name);
            if (at < 0)
                return "pages: " + pages.names.join(", ");
            kept.page = at;
            return name;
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

    QtObject {
        id: pages
        readonly property var names: ["shapes", "parts", "more", "states"] // as `pole call gallery` takes them
        readonly property var titles: ["Shapes", "Parts", "More", "States"]
        readonly property var files: ["Shapes.qml", "Parts.qml", "More.qml", "States.qml"]
    }

    LazyLoader {
        id: loader
        active: root.open

        FloatingWindow {
            id: window

            function shot(path: string): void {
                page.grabToImage(image => image.saveToFile(path));
            }

            title: "pole gallery"
            implicitWidth: 1240
            implicitHeight: 860
            color: Livery.bgGround
            onVisibleChanged: if (!visible) root.open = false

            Item {
                id: keys
                anchors.fill: parent
                focus: true
                Keys.forwardTo: body.item ? [body.item] : []
                Keys.onPressed: event => {
                    Modality.keys = true;
                    const act = {
                        [Qt.Key_Escape]: () => root.open = false,
                        [Qt.Key_T]: () => Livery.theme = Livery.themes[(Livery.themes.indexOf(Livery.theme) + 1) % Livery.themes.length],
                        [Qt.Key_M]: () => Motion.forceReduced = !Motion.forceReduced
                    };
                    if (!act[event.key])
                        return;
                    act[event.key]();
                    event.accepted = true;
                }

                Item {
                    id: header
                    width: parent.width
                    height: 2 * Livery.sizeHeightTouch

                    Tabs {
                        x: Livery.spaceSection
                        anchors.verticalCenter: parent.verticalCenter
                        model: pages.titles
                        current: kept.page
                        onChosen: i => kept.page = i
                    }
                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: Livery.spaceSection
                        anchors.verticalCenter: parent.verticalCenter
                        type: Livery.typeLabelPointer
                        color: Livery.textTertiary
                        text: `T theme ${Livery.theme} · M motion ${Motion.reduced ? "reduced" : "full"} · Esc close`
                    }
                }

                ScrollArea {
                    anchors.fill: parent
                    anchors.topMargin: header.height
                    contentHeight: page.height

                    Rectangle {
                        id: page
                        width: parent.width
                        height: body.item?.implicitHeight ?? 0
                        color: Livery.bgGround

                        Loader {
                            id: body
                            width: parent.width
                            source: pages.files[kept.page] ?? pages.files[0]
                        }
                    }
                }
            }
        }
    }
}

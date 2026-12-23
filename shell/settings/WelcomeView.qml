import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.settings

// The steps of the first run, one at a time. Enter goes on, from the choice too.
FocusScope {
    id: root

    required property var steps // "welcome", "island", "keys", "theme": those there are
    required property int step
    readonly property string name: steps[step] ?? ""

    property var before // what it was when this step came, for skip
    property bool copied: false
    // the keys nothing else uses yet
    property var free: []

    signal went(int step)
    signal finished

    function next(): void {
        step + 1 < steps.length ? went(step + 1) : finished();
    }
    function arrive(): void {
        before = Config.base.islandShape;
        copied = false;
        if (name === "keys")
            free = Binds.all.filter(a => !Binds.of(a.id) && Binds.taken(a.key, a.id) === "");
        (name === "island" ? shapes : name === "theme" ? themes : go).forceActiveFocus(Qt.TabFocusReason);
    }
    onNameChanged: Qt.callLater(arrive)
    Component.onCompleted: Qt.callLater(arrive)

    readonly property string lines: free.length > 0 ? NiriFile.write(NiriFile.bindsOf(free)) : ""

    focus: true
    implicitHeight: column.implicitHeight + 2 * Spec.welcomePadding

    Column {
        id: column
        x: Spec.welcomePadding
        y: Spec.welcomePadding
        width: parent.width - 2 * x
        spacing: Livery.spacePanel

        Row {
            spacing: Livery.spaceChip
            Accessible.role: Accessible.StaticText
            Accessible.name: `step ${root.step + 1} of ${root.steps.length}`

            Repeater {
                model: root.steps.length

                Rectangle {
                    required property int index
                    width: Spec.welcomeStep
                    height: Kit.Spec.sectorHeight
                    radius: Kit.Spec.sectorRadius
                    color: index <= root.step ? Livery.textPrimary : Livery.lineDefault
                }
            }
        }
        Column {
            width: parent.width
            spacing: Kit.Spec.fieldLabelGap

            Label {
                width: parent.width
                font.pixelSize: Spec.welcomeTitle
                lineHeight: Math.round(Livery.typeTitlePointer.lineHeight * Spec.welcomeTitle)
                text: ({
                    welcome: "pole is running",
                    island: "where the island sits",
                    keys: "keys to open pole",
                    theme: "dark or light"
                })[root.name] ?? ""
            }
            Label {
                width: parent.width
                color: Livery.textTertiary
                wrapMode: Text.Wrap
                text: ({
                    welcome: `${root.steps.length === 4 ? "three" : "two"} choices and you're done. all of it is in settings later`,
                    island: "the island at the top of the screen changes as you pick",
                    keys: "pole sets no key by itself, and does not change niri's config. copy these lines into it",
                    theme: `the island, the ${Pages.bottom} and the windows of pole all change together`
                })[root.name] ?? ""
            }
        }

        Column {
            visible: root.name === "welcome"

            Repeater {
                model: root.steps.slice(1)

                Row {
                    required property int index
                    required property string modelData
                    height: Livery.sizeHeightDefault
                    spacing: Livery.spaceControls

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        type: Livery.typeLabelPointer
                        color: Livery.textTertiary
                        text: `0${parent.index + 1}`
                    }
                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: ({ island: "island", keys: "keys", theme: "theme" })[parent.modelData]
                    }
                }
            }
        }

        ShapePicker {
            id: shapes
            width: parent.width
            visible: root.name === "island"
            onPicked: root.next()
        }

        Column {
            width: parent.width
            spacing: Livery.spaceControls
            visible: root.name === "keys"

            Well {
                width: parent.width

                Repeater {
                    model: root.free.slice(0, Spec.welcomeKeys)
                    visible: false // the well counts its visible rows

                    Item {
                        required property var modelData
                        width: parent.width
                        height: Livery.sizeHeightDefault

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.modelData.title
                        }
                        Row {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Livery.spaceChip

                            Repeater {
                                model: Binds.show(modelData.key)

                                Keycap {
                                    required property string modelData
                                    text: modelData
                                }
                            }
                        }
                    }
                }
            }
            Label {
                type: Livery.typeCaptionPointer
                color: Livery.textTertiary
                text: `and ${root.free.length - Spec.welcomeKeys} more; change any of them in settings › keybinds`
                visible: root.free.length > Spec.welcomeKeys
            }
            Row {
                width: parent.width
                spacing: Livery.spaceControls

                Segmented {
                    id: format
                    model: ["nix", "kdl"]
                    current: NiriFile.nix ? 0 : 1
                    Accessible.name: "format"
                    onChosen: i => { NiriFile.nix = i === 0; root.copied = false; }
                    onPicked: go.clicked()
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - format.width - parent.spacing
                    type: Livery.typeCaptionPointer
                    color: Livery.textTertiary
                    wrapMode: Text.Wrap
                    text: NiriFile.nix ? "for home-manager, in wayland.windowManager.niri.settings; then rebuild"
                        : `for the binds block of ${NiriFile.shortPath}`
                }
            }
        }

        Column {
            width: parent.width
            spacing: Livery.spacePanel
            visible: root.name === "theme"

            Sample {
                anchors.horizontalCenter: parent.horizontalCenter
                ink: Livery.palettes[Config.now.theme]
                text: Pages.say("theme", Config.now.theme)
            }
            Segmented {
                id: themes
                readonly property var values: Config.all.theme.of
                anchors.horizontalCenter: parent.horizontalCenter
                model: values.map(v => Pages.say("theme", v))
                current: values.indexOf(Config.now.theme)
                Accessible.name: "theme"
                onChosen: i => Config.set("theme", values[i])
                onPicked: root.next()
            }
        }

        Item {
            width: parent.width
            height: go.height

            Button {
                kind: "ghost"
                text: ({ welcome: "use defaults", island: "skip", keys: "not now", theme: "back" })[root.name] ?? ""
                onClicked: {
                    if (root.name === "welcome")
                        return root.finished();
                    if (root.name === "theme")
                        return root.went(root.step - 1);
                    if (root.name === "island")
                        Config.set("islandShape", root.before);
                    root.next();
                }
            }
            Button {
                id: go
                anchors.right: parent.right
                kind: "primary"
                key: activeFocus ? "↵" : ""
                text: root.name === "welcome" ? "start" : root.name === "keys" && !root.copied ? "copy the lines"
                    : root.step + 1 === root.steps.length ? "done" : "next"
                onClicked: {
                    if (root.name !== "keys" || root.copied)
                        return root.next();
                    Quickshell.execDetached(["wl-copy", "--", root.lines]);
                    root.copied = true;
                    finish();
                }
            }
        }
    }
}

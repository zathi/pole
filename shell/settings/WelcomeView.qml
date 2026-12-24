import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.settings

// The steps of the first run, one at a time. Enter goes on, from the choice too.
FocusScope {
    id: root

    required property var steps // "welcome", "island", "theme"
    required property int step
    readonly property string name: steps[step] ?? ""

    property var before // what it was when this step came, for skip

    signal went(int step)
    signal finished

    function next(): void {
        step + 1 < steps.length ? went(step + 1) : finished();
    }
    function arrive(): void {
        before = Config.base.islandShape;
        (name === "island" ? shapes : name === "theme" ? themes : go).forceActiveFocus(Qt.TabFocusReason);
    }
    onNameChanged: Qt.callLater(arrive)
    Component.onCompleted: Qt.callLater(arrive)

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
            Accessible.name: `Step ${root.step + 1} of ${root.steps.length}`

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
                    welcome: "Pole is running",
                    island: "Where the island sits",
                    theme: "Dark or light"
                })[root.name] ?? ""
            }
            Label {
                width: parent.width
                color: Livery.textTertiary
                wrapMode: Text.Wrap
                text: ({
                    welcome: "A tap of Mod opens the panel. Two choices here, and all of it is in settings later",
                    island: "The island at the top of the screen changes as you pick",
                    theme: `The island, the ${Pages.bottom} and the windows of Pole all change together`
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
                        text: ({ island: "Island", theme: "Theme" })[parent.modelData]
                    }
                }
            }
        }

        ShapePicker {
            id: shapes
            direct: true
            width: parent.width
            visible: root.name === "island"
            onPicked: root.next()
        }

        Column {
            width: parent.width
            spacing: Livery.spacePanel
            visible: root.name === "theme"

            Sample {
                width: parent.width
                ink: Livery.palettes[Config.now.theme]
                text: Pages.shown("theme", Config.now.theme)
            }
            Segmented {
                id: themes
                readonly property var values: Config.all.theme.of
                anchors.horizontalCenter: parent.horizontalCenter
                model: values.map(v => Pages.shown("theme", v))
                current: values.indexOf(Config.now.theme)
                Accessible.name: "Theme"
                onChosen: i => {
                    Shared.themeFrom = themes;
                    Config.set("theme", values[i]);
                }
                onPicked: root.next()
            }
        }

        Item {
            width: parent.width
            height: go.height

            Button {
                kind: "ghost"
                text: ({ welcome: "Use defaults", island: "Skip", theme: "Back" })[root.name] ?? ""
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
                text: root.name === "welcome" ? "Start" : root.step + 1 === root.steps.length ? "Done" : "Next"
                onClicked: root.next()
            }
        }
    }
}

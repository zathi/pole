import QtQuick
import qs.kit
import qs.config
import qs.settings

// One setting by its name, with the control its kind of value asks for.
SettingRow {
    id: root

    required property string name
    readonly property var kind: Config.all[name]
    readonly property var value: Config.now[name]
    readonly property bool typed: typeof kind.is === "string" && !kind.of || Array.isArray(kind.is)

    title: Pages.settings[name].title
    readonly property string why: Pages.settings[name].why?.() ?? "" // it cannot be used now
    text: why || Pages.settings[name].text
    enabled: why === ""
    changed: Config.changed(name)
    // the choices already take the room of a narrow row; the point stays
    delta: typed || kind.of && width < Spec.deltaWidth ? "" : `${Pages.say(name, kind.is)} → ${Pages.say(name, value)}`

    Loader {
        sourceComponent: root.typed ? words : root.kind.of ? choice : flip
    }

    Component {
        id: flip
        Toggle {
            on: root.value
            Accessible.name: root.title
            onToggled: on => Config.set(root.name, on)
        }
    }
    Component {
        id: choice
        Segmented {
            model: root.kind.of.map(v => Pages.say(root.name, v))
            current: root.kind.of.indexOf(root.value)
            Accessible.name: root.title
            onChosen: i => Config.set(root.name, root.kind.of[i])
        }
    }
    // kept on Enter, or when you leave it
    Component {
        id: words
        Field {
            id: field

            readonly property string kept: Pages.say(root.name, root.value)

            input.Accessible.name: root.title
            onKeptChanged: text = kept
            Component.onCompleted: text = kept

            Connections {
                target: field.input
                function onEditingFinished(): void {
                    if (field.text !== field.kept)
                        Config.set(root.name, Pages.parse(root.name, field.text));
                    field.text = field.kept;
                }
            }
        }
    }
}

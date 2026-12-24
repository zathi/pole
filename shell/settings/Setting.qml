import QtQuick
import qs.kit
import qs.config
import qs.settings

// One setting by its name, with the control its kind of value asks for. With a
// profile, it is what that profile says.
SettingRow {
    id: root

    required property string name
    readonly property var kind: Config.all[name]
    property string profile
    readonly property var usual: profile === "" ? kind.is : Draft.base[name]
    readonly property var value: profile === "" ? Draft.base[name] : Draft.profileSet(profile)[name] ?? usual
    readonly property var over: profile === "" ? Draft.profileSet(Config.profile)[name] : undefined // the profile in force has its own
    // what may be picked, and what was, when a file still says it
    readonly property var choices: {
        const all = Pages.settings[name].of ?? kind.of ?? [], able = Pages.settings[name].able;
        const of = able ? all.filter(v => able(v)) : all;
        return of.includes(value) ? of : of.concat([value]);
    }
    readonly property bool typed: typeof kind.is === "string" && !kind.of || Array.isArray(kind.is)

    title: Pages.settings[name].title
    readonly property string why: profile === "" ? Pages.settings[name].why?.() ?? "" : "" // it cannot be used now
    readonly property string note: Pages.settings[name].note?.() ?? "" // what its value brings
    // only what prevents a mistake is on show; the rest is for the search and screen readers
    hint: Pages.settings[name].text
    sub: profile === "" && !!Pages.settings[name].under
    text: why || (over === undefined ? note || (Pages.settings[name].says ? hint : "")
        : `${Pages.capital(Config.profile)} has its own: ${Pages.say(name, over)}. This is for the rest of the time`)
    enabled: why === ""
    changed: !Config.same(value, usual)
    selected: Pages.found === name
    delta: typed ? "" : `${Pages.shown(name, usual)} → ${Pages.shown(name, value)}`

    signal chose(to: var)

    function choose(to: var): void {
        if (profile === "")
            Draft.put({ [name]: to });
        else
            Draft.setProfile(profile, { set: { [name]: to } });
        Draft.show(name, "");
        chose(to);
    }

    Loader {
        sourceComponent: root.typed ? words : root.kind.of ? choice : flip
    }

    Component {
        id: flip
        Toggle {
            on: root.value
            Accessible.name: root.title
            Accessible.description: root.text || root.hint
            onToggled: on => root.choose(on)
        }
    }
    Component {
        id: choice
        Segmented {
            model: root.choices.map(v => Pages.shown(root.name, v))
            current: root.choices.indexOf(root.value)
            Accessible.name: root.title
            Accessible.description: root.text || root.hint
            onChosen: i => root.choose(root.choices[i])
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
                    const to = Pages.parse(root.name, field.text);
                    if (field.text !== field.kept && Config.fits(root.name, to))
                        root.choose(to);
                    field.text = field.kept;
                }
            }
        }
    }
}

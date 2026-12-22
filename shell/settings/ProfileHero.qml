import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// What the profile changes, and whether it is in force.
Hero {
    id: root

    readonly property string name: Pages.open
    readonly property var set: Config.profileSet(name)
    readonly property var changes: Object.keys(set)
    readonly property bool on: Profiles.active === name
    readonly property string reason: Profiles.reason(name)

    shaded: false
    caption: on ? "in force · " + (Profiles.hand === name ? "you picked it" : reason)
        : Profiles.active !== "" ? `${Profiles.active} is in force`
        : reason !== "" ? "waits for its next time · " + reason : "not in force"
    buttons: [
        Button {
            text: root.on ? "stop using" : "use now"
            onClicked: root.on ? Profiles.stop() : Profiles.use(root.name)
        }
    ]

    Column {
        anchors.centerIn: parent
        spacing: Spec.gap

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            type: Livery.typeDisplaySPointer
            color: Dark.textPrimary
            text: root.name
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Spec.chips
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Dark.textBody
            text: root.changes.map(n => `${Pages.settings[n].title}: ${Pages.say(n, root.set[n])}`).join(" · ")
            visible: text !== ""
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            color: Dark.textSecondary
            text: "it changes nothing yet"
            visible: root.changes.length === 0
        }
    }
}

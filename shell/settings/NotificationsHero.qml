import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The size a notification takes, with its words. Try sends a real one.
Hero {
    id: root

    shaded: false
    caption: Notifications.available ? `stays ${Pages.say("closeAfter", Config.now.closeAfter)}` : Notifications.why
    buttons: [
        Button {
            text: "try a notification"
            enabled: Notifications.available && !note.running
            onClicked: note.running = true
        }
    ]

    TryNote { id: note }

    Rectangle {
        anchors.centerIn: parent
        width: Spec.openWidth
        height: Spec.openHeight
        radius: Spec.openRadius
        color: Dark.bgFloat
        border.width: Spec.line
        border.color: Dark.lineDefault

        Label {
            anchors.centerIn: parent
            type: Livery.typeTitlePointer
            color: Dark.textPrimary
            text: note.text
        }
    }
}

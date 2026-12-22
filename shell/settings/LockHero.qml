import QtQuick
import qs
import qs.kit
import qs.config
import qs.lock as Lock
import qs.settings

// The lock, small: its backdrop and its clock. Try is the real one, which only
// your password opens.
Hero {
    id: root

    label: "lock & login"
    title: Lock.Now.time
    size: Spec.heroValue
    rise: Spec.heroValueRise
    pictured: true
    caption: Config.now.lockByItself ? "locks by itself" : "locks only when you ask"
    buttons: [
        Button { text: "lock now"; onClicked: Shared.lockNow() }
    ]

    Lock.Backdrop {
        anchors.fill: parent
        k: Spec.hero / Lock.Spec.height
    }
}

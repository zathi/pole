import QtQuick
import qs
import qs.kit
import qs.services
import qs.lock as Lock
import qs.settings

// The lock, small: its backdrop, its clock and what it shows beside it. Try is the
// real one, which only your password opens.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property var pills: view.lockFollowsTheme ? Ink.shell : Dark

    title: Lock.Now.time
    size: Spec.heroValue
    rise: Spec.heroValueRise
    pictured: true
    caption: [!view.lockByItself || view.lockAfter === 0 ? "Locks only when you ask" : `Locks after ${view.lockAfter} min`,
        view.lockByItself && view.lockOnSuspend ? "and before sleep" : ""].filter(t => t !== "").join(", ")
    buttons: [
        Button { text: "Lock now"; onClicked: Shared.lockNow() }
    ]

    back: Lock.Backdrop {
        width: parent.width
        height: Spec.hero
        k: Spec.hero / Lock.Spec.height
    }

    component Part: Lock.LockPill {
        id: part
        look: root.pills
        property bool on: true
        anchors.right: parent.right
        opacity: on ? root.rest : 0
        visible: opacity > 0
        Behavior on opacity { enabled: root.shrink === 0; NumberAnimation { duration: Motion.fade } }
    }
    front: Column {
        anchors.right: parent?.right
        anchors.rightMargin: Spec.heroPadding
        y: Spec.heroPadding
        spacing: Spec.labelGap

        Part {
            on: root.view.lockMedia
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "pause"; color: root.pills.textPrimary }
            Label { anchors.verticalCenter: parent.verticalCenter; color: root.pills.textBody; text: "What plays" }
        }
        Part {
            on: root.view.lockCount
            Point { anchors.verticalCenter: parent.verticalCenter; flag: root.pills.signalAsk }
            Label { anchors.verticalCenter: parent.verticalCenter; color: root.pills.textBody; text: `${Lock.Now.waiting || 2} waiting` }
        }
    }
}

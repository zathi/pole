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

    title: Lock.Now.time
    size: Spec.heroValue
    rise: Spec.heroValueRise
    pictured: true
    caption: [!view.lockByItself || view.lockAfter === 0 ? "locks only when you ask" : `locks after ${view.lockAfter} min`,
        view.lockByItself && view.lockOnSuspend ? "and before sleep" : ""].filter(t => t !== "").join(", ")
    buttons: [
        Button { text: "lock now"; onClicked: Shared.lockNow() }
    ]

    Lock.Backdrop {
        width: parent.width
        height: Spec.hero
        k: Spec.hero / Lock.Spec.height
    }

    component Part: Lock.LockPill {
        id: part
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
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "pause"; color: Dark.textPrimary }
            Label { anchors.verticalCenter: parent.verticalCenter; color: Dark.textBody; text: "what plays" }
        }
        Part {
            on: root.view.lockCount
            Point { anchors.verticalCenter: parent.verticalCenter; flag: Dark.signalAsk }
            Label { anchors.verticalCenter: parent.verticalCenter; color: Dark.textBody; text: `${Lock.Now.waiting || 2} waiting` }
        }
    }
}

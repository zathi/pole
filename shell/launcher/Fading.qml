import QtQuick
import qs
import qs.kit
import qs.launcher

// On an opacity: comes as a new row does, and leaves as one.
Behavior {
    id: root

    SequentialAnimation {
        PauseAnimation { duration: root.targetValue > 0 ? Motion.ms(Spec.rowWait) : 0 }
        NumberAnimation { duration: root.targetValue > 0 ? Motion.fade : Motion.delay }
    }
}

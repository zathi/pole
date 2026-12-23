import QtQuick
import qs
import qs.island

Item {
    Row {
        anchors.centerIn: parent
        spacing: Spec.strokeGap

        Repeater {
            model: Startup.stages.length

            Rectangle {
                required property int index
                readonly property bool on: Startup.lit.includes(index)

                width: Spec.strokeWidth
                height: Spec.strokeHeight
                radius: width / 2
                color: Startup.flash ? Livery.signalAsk : on ? Startup.colors[index] : Livery.lineDefault
            }
        }
    }
}

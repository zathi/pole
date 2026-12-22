import QtQuick
import qs
import qs.kit
import qs.services
import qs.island

// The thin strip over a game: how hot the card is, and the time.
Row {
    anchors.centerIn: parent
    spacing: Livery.spacePanel

    component Value: Mono {
        color: Dark.textPrimary
    }

    Value {
        text: `${Gpu.degrees}°`
        visible: Gpu.degrees > 0
    }
    Value { text: Agenda.time(Agenda.now) }

    Component.onCompleted: Gpu.users++
    Component.onDestruction: Gpu.users--
}

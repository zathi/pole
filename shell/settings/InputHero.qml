import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The keyboard layout in use.
Hero {
    readonly property int delay: NiriFile.written("keyboard/repeat-delay") ?? Spec.repeatDelay
    readonly property int rate: NiriFile.written("keyboard/repeat-rate") ?? Spec.repeatRate

    shaded: false
    caption: !Niri.available ? Niri.why : `a held key repeats ${rate} times a second, after ${delay} ms`
    buttons: Button {
        text: "next layout"
        visible: Niri.layouts.length > 1
        onClicked: Niri.act({ SwitchLayout: { layout: "Next" } })
    }

    Label {
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * x
        elide: Text.ElideRight
        type: Livery.typeDisplaySPointer
        color: Niri.layouts.length > 0 ? Dark.textPrimary : Dark.textTertiary
        text: Niri.layouts[Niri.layout] ?? "no layout"
    }
}

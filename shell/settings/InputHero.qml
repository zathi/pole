import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The keyboard layout in use.
Hero {
    readonly property int delay: NiriFile.inputValue("keyboard/repeat-delay", Spec.repeatDelay)
    readonly property int rate: NiriFile.inputValue("keyboard/repeat-rate", Spec.repeatRate)

    label: "Keyboard & mouse"
    title: Niri.layouts[Niri.layout] ?? "No layout"
    titleColor: Niri.layouts.length > 0 ? Livery.textPrimary : Livery.textTertiary
    caption: !Niri.available ? Niri.why : `A held key repeats ${rate} times a second, after ${delay} ms`
    buttons: Button {
        text: "Next layout"
        visible: Niri.layouts.length > 1
        onClicked: Niri.act({ SwitchLayout: { layout: "Next" } })
    }
}

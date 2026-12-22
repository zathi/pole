import QtQuick
import qs
import qs.pills

// Under an app: open, focused, or asking for attention. The same marks as the
// hours of the ruler.
Rectangle {
    property bool focused: false
    property bool asks: false

    width: focused ? Spec.tickFocused : Spec.tick
    height: Spec.tickHeight
    radius: Spec.tickRadius
    color: asks ? Dark.signalCaution : focused ? Dark.textPrimary : Dark.textTertiary
}

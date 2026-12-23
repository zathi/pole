import QtQuick
import qs
import qs.pills

// Under an app: open, focused, or asking for attention. The same marks as the
// hours of the ruler.
Rectangle {
    property bool focused: false
    property bool asks: false
    property var ink: Livery

    width: focused ? Spec.tickFocused : Spec.tick
    height: Spec.tickHeight
    radius: Spec.tickRadius
    color: asks ? ink.signalCaution : focused ? ink.textPrimary : ink.textTertiary
}

import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The connection in use, by the name a person knows it by.
Hero {
    shaded: false
    caption: !Network.available ? Network.why : !Network.connected ? "not connected"
        : Network.portal ? "this network wants you to sign in" : Network.online ? "connected" : "connected, with no internet"

    Label {
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * x
        elide: Text.ElideRight
        type: Livery.typeDisplaySPointer
        color: Network.connected ? Dark.textPrimary : Dark.textTertiary
        text: !Network.connected ? "no network" : Privacy.hides("networks") ? "your network" : Network.name
    }
}

import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The connection in use, by the name a person knows it by.
Hero {
    label: "network"
    title: !Network.connected ? "no network" : Privacy.hides("networks") ? "your network" : Network.name
    titleColor: Network.connected ? Livery.textPrimary : Livery.textTertiary
    caption: !Network.available ? Network.why : !Network.connected ? "not connected"
        : Network.portal ? "this network wants you to sign in" : Network.online ? "connected" : "connected, with no internet"
}

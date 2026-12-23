import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The connection in use, by the name a person knows it by.
Hero {
    label: "Network"
    title: !Network.connected ? "No network" : Privacy.hides("networks") ? "Your network" : Network.name
    titleColor: Network.connected ? Livery.textPrimary : Livery.textTertiary
    caption: !Network.available ? Network.why : !Network.connected ? "Not connected"
        : Network.portal ? "This network wants you to sign in" : Network.online ? "Connected" : "Connected, with no internet"
}

import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The connection in use, by the name a person knows it by.
Hero {
    id: root

    // the bars of the wi-fi in use, lit up to how strong it is
    readonly property real strong: Network.wired ? 1 : Network.joined?.signalStrength ?? 0

    drop: upright ? -1 : Spec.networkTop
    point: !Network.connected ? Livery.textDisabled : Network.online ? Livery.signalOk : Livery.signalCaution
    label: state
    title: !Network.connected ? "No network" : Privacy.hides("networks") ? "Your network" : Network.name
    titleColor: Network.connected ? Livery.textPrimary : Livery.textTertiary
    readonly property string state: !Network.available ? Network.why : !Network.connected ? "Not connected"
        : Network.portal ? "This network wants you to sign in" : Network.online ? "Connected" : "Connected, with no internet"
    caption: !Network.available ? "" : Network.wired ? "By cable" : Network.hasWifi ? "Wi-Fi · passwords stay with NetworkManager" : Pages.capital(Network.wifiWhy)
    buttons: [
        Button {
            text: "Disconnect"
            visible: Network.joined !== null
            onClicked: Network.leave(Network.joined)
        }
    ]

    // an arc for each third, over a point: the icon, very large
    Signal {
        x: root.upright ? (parent.width - width) / 2 : parent.width - width - Spec.heroPadding
        y: root.upright ? Spec.signalTop : (parent.height - height) / 2
        width: root.upright ? Spec.signalWide : Spec.signal
        height: width
        line: Spec.signalLine
        strong: root.strong
        on: Network.joined !== null
        unlit: Livery.lineDefault
        visible: (root.upright || root.width >= Spec.sampleLeast) && Network.wired === null && Network.hasWifi
    }
}

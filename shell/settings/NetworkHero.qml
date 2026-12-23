import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.kit as Kit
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
    Shape {
        id: arcs
        readonly property real k: width / Kit.Spec.glyphGrid

        x: root.upright ? (parent.width - width) / 2 : parent.width - width - Spec.heroPadding
        y: root.upright ? Spec.signalTop : (parent.height - height) / 2
        width: root.upright ? Spec.signalWide : Spec.signal
        height: width
        visible: (root.upright || root.width >= Spec.sampleLeast) && Network.wired === null && Network.hasWifi
        preferredRendererType: Shape.CurveRenderer

        component Arc: ShapePath {
            property real from
            strokeColor: Network.joined !== null && root.strong > from ? Livery.textPrimary : Livery.lineDefault
            strokeWidth: Spec.signalLine
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
        }
        Arc { from: 0.66; scale: Qt.size(arcs.k, arcs.k); PathSvg { path: "M3 8a10 10 0 0 1 14 0" } }
        Arc { from: 0.33; scale: Qt.size(arcs.k, arcs.k); PathSvg { path: "M5.5 10.8a6.5 6.5 0 0 1 9 0" } }
        Arc { from: 0; scale: Qt.size(arcs.k, arcs.k); PathSvg { path: "M8 13.6a3 3 0 0 1 4 0" } }
        ShapePath {
            scale: Qt.size(arcs.k, arcs.k)
            strokeWidth: -1
            fillColor: Network.joined !== null ? Livery.textPrimary : Livery.lineDefault
            PathSvg { path: "M9 16.2a1 1 0 1 0 2 0a1 1 0 1 0 -2 0z" }
        }
    }
}

import QtQuick
import Quickshell.Networking as Net
import qs
import qs.kit
import qs.panels as Panels
import qs.services
import qs.settings

// Wi-Fi, with the list the quick settings have, and the network in use.
Cards {
    id: root

    readonly property var joined: Network.joined

    function securityOf(kind: int): string {
        const T = Net.WifiSecurityType;
        return [T.Open].includes(kind) ? "None" : kind === T.Owe ? "OWE" : [T.Sae, T.Wpa3SuiteB192].includes(kind) ? "WPA3"
            : [T.Wpa2Psk, T.Wpa2Eap].includes(kind) ? "WPA2" : [T.WpaPsk, T.WpaEap].includes(kind) ? "WPA"
            : [T.StaticWep, T.DynamicWep].includes(kind) ? "WEP" : "Unknown";
    }

    Card {
        at: "left"
        label: "Networks around"
        head: Toggle {
            on: Network.wifiOn
            visible: Network.hasWifi
            Accessible.name: "Wi-Fi"
            onToggled: on => Network.setWifi(on)
        }

        SettingRow {
            title: Network.hasWifi ? "Wi-Fi is off" : "No Wi-Fi"
            text: Network.hasWifi ? "" : Pages.capital(Network.wifiWhy)
            enabled: false
            visible: !Network.wifiOn
        }
        Item {
            width: parent?.width ?? 0
            height: list.height + Livery.spaceIconLabel
            visible: Network.wifiOn

            Panels.WifiPage {
                id: list
                x: Livery.spaceIconLabel
                width: parent.width - 2 * x
                full: true
            }
        }
    }
    Card {
        at: "right"
        label: "In use"

        Fact {
            title: "Connection"
            value: !Network.connected ? "None" : Network.wired ? "Cable" : "Wi-Fi"
        }
        Fact {
            title: "Internet"
            value: !Network.connected ? "No" : Network.portal ? "Wants you to sign in" : Network.online ? "Yes" : "No"
        }
        Fact {
            title: "Signal"
            value: `${Math.round(100 * (root.joined?.signalStrength ?? 0))}%`
            visible: root.joined !== null && Network.wired === null
        }
        Fact {
            title: "Security"
            value: root.securityOf(root.joined?.security)
            visible: root.joined !== null && Network.wired === null
        }
        SettingRow {
            title: "Forget this network"
            text: "Its password goes too"
            visible: root.joined !== null

            HoldButton {
                text: "Forget"
                onConfirmed: Network.forget(root.joined)
            }
        }
    }
}

import QtQuick
import qs
import qs.kit
import qs.panels as Panels
import qs.services
import qs.settings

// Wi-fi, with the list the quick settings have.
Column {
    id: root

    spacing: Spec.gap

    Group {
        width: parent.width

        SettingRow {
            title: "wi-fi"
            text: Network.hasWifi ? "passwords stay with NetworkManager" : Network.wifiWhy
            enabled: Network.hasWifi

            Toggle {
                on: Network.wifiOn
                Accessible.name: "wi-fi"
                onToggled: on => Network.setWifi(on)
            }
        }
    }
    Panels.WifiPage {
        width: parent.width
        full: true
        visible: Network.wifiOn
    }
}

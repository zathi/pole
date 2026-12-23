pragma Singleton

import Quickshell
import qs.config
import qs.services

// Settings you can change right in the results. value and on are functions, so a
// row follows its service. step returns false at an end, where the kerb grows.
Singleton {
    readonly property var all: [
        {
            key: "volume", text: "Volume", words: "sound audio", icon: "volume", there: Audio.available,
            where: () => Audio.nameOf(Audio.sink), high: Audio.loud,
            value: () => Audio.volume, set: to => Audio.setVolume(to), step: (up, small) => Audio.step(up, small)
        },
        {
            key: "sound", text: "Sound", words: "volume mute audio", icon: "volume", there: Audio.available,
            where: () => Audio.nameOf(Audio.sink),
            on: () => !Audio.muted, turn: on => Audio.mute(!on)
        },
        {
            key: "microphone", text: "Microphone", words: "input mute audio", icon: "microphone", there: Audio.hasSource,
            where: () => Audio.nameOf(Audio.source),
            on: () => !Audio.sourceMuted, turn: on => Audio.muteSource(!on)
        },
        {
            key: "brightness", text: "Brightness", words: "screen display backlight", icon: "brightness", there: Backlight.available,
            where: () => "",
            value: () => Backlight.percent, set: to => Backlight.set(to), step: (up, small) => Backlight.step(up, small)
        },
        {
            key: "wifi", text: "Wi-Fi", words: "wifi network internet wireless", icon: "wifi", there: Network.hasWifi,
            where: () => Privacy.hides("networks") ? "" : Network.joined?.name ?? "",
            on: () => Network.wifiOn, turn: on => Network.setWifi(on)
        },
        {
            key: "bluetooth", text: "Bluetooth", words: "devices headphones", icon: "bluetooth", there: Bluetooth.available,
            where: () => "",
            on: () => Bluetooth.on, turn: on => Bluetooth.set(on)
        }
    ].filter(d => d.there)
}

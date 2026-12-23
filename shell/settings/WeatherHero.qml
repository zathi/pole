import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The weather there now, in the unit you are picking. What was not saved yet was not
// asked either.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property bool placed: Weather.placed(view.weatherCity)
    readonly property bool here: view.weather && Weather.on && Weather.city.join() === view.weatherCity.join()
    readonly property bool known: here && Weather.known

    label: placed ? view.weatherCity[0] : ""
    title: known ? Weather.degrees(Weather.celsius, view.weatherUnit) : view.weather && placed ? "–" : "Weather"
    ring: known ? (Weather.raining ? ink.signalAsk : ink.textPrimary) : null
    caption: !view.weather ? "Off · nothing is asked"
        : !placed ? "Pick a city"
        : !here ? "Asked once you save"
        : !known ? Weather.why || "Asking Open-Meteo"
        : Weather.raining ? "Rain now"
        : Weather.rain > 0 ? `Rain at ${Agenda.time(new Date(Weather.rain))}` : "No rain in the next 12 hours"
}

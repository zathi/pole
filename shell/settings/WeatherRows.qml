import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.services
import qs.settings

// The city of the weather, looked for in a list that is on this computer.
Cards {
    id: root

    readonly property var city: Draft.base.weatherCity
    property string asked
    readonly property var found: asked === "" ? [] : look(asked)

    // what starts with the words comes first, and the larger before the smaller
    function look(text: string): var {
        const words = text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase().trim().split(/\s*,\s*/);
        if (words[0].length < 2)
            return [];
        const lines = list.lines, found = [];
        for (let i = 0; i < lines.length && found.length < Spec.cities; i++) {
            const line = lines[i];
            if (!line.startsWith(words[0]) && !line.includes(";" + words[0]))
                continue;
            const [keys, name, where, lat, lon] = line.split("\t");
            // "santiago, chile"
            const rest = where.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
            if (keys.split(";").some(k => k.startsWith(words[0])) && words.slice(1).every(w => rest.includes(w)))
                found.push({ name, where, place: [[name, where.split(", ").pop()].filter(w => w).join(", "), lat, lon] });
        }
        return found;
    }

    FileView {
        id: list
        property var lines: []
        path: Quickshell.shellPath("services/cities.tsv")
        onLoaded: lines = text().split("\n")
    }

    Card {
        at: "right"
        label: "Where"

        SettingRow {
            title: "City"
            text: Weather.placed(root.city) ? root.city[0] : "None picked"
            changed: Weather.placed(root.city)

            Button {
                size: Livery.sizeHeightDense
                text: "Clear"
                visible: Weather.placed(root.city)
                onClicked: {
                    Draft.put({ weatherCity: [] });
                    Draft.show("weatherCity", "");
                }
            }
        }
        SettingRow {
            title: "Find a city"
            text: "In a list on this computer"

            SearchField {
                id: field
                width: Spec.pickWidth
                slash: false
                placeholder: "City"
                onEdited: root.asked = text
            }
        }
        Repeater {
            model: ScriptModel { values: [...root.found] }
            visible: false // the group counts its visible rows

            SettingRow {
                id: result

                required property var modelData
                title: modelData.name
                text: modelData.where

                Button {
                    size: Livery.sizeHeightDense
                    text: "Pick"
                    Accessible.name: `Pick ${result.title}, ${result.text}`
                    onClicked: {
                        const place = result.modelData.place;
                        field.text = "";
                        Draft.put({ weatherCity: place });
                        Draft.show("weatherCity", "");
                    }
                }
            }
        }
        SettingRow {
            title: "No city with that name"
            text: "Only those of more than 15,000 people are here; try a larger one nearby"
            visible: field.text.trim().length > 1 && root.found.length === 0 && list.lines.length > 0
        }
    }
    Card {
        at: "left"
        label: "Where it comes from"

        SettingRow {
            title: "Open-Meteo"
            text: "Asked every 30 minutes while this is on; only the coordinates of the city leave this computer. The cities are from GeoNames"
        }
    }
}

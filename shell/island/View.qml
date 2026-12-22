import QtQuick
import qs.island

// One thing the island can be: a size and what goes inside it. key changes when
// the content does, so the words leave before the next ones arrive.
QtObject {
    property string key
    property real width: Spec.restWidth
    property real height: Spec.restHeight
    property real radius: Spec.restRadius
    property Component content
    property string flag: "" // the rim: "", "ask", "critical"
}

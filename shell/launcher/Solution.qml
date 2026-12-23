import QtQuick
import qs.launcher
import "calc.js" as Calc

// What a sum comes to, on every key.
QtObject {
    id: root

    property string sum
    readonly property var result: Calc.solve(sum, Sums.ans)
    readonly property bool failed: result.error !== undefined
    readonly property bool ready: !failed && !result.empty && result.whole
    readonly property string text: failed || result.empty ? "" : Calc.write(result.value) + (result.unit ? " " + result.unit : "")
    readonly property string bare: ready ? Calc.bare(result.value) : ""
}

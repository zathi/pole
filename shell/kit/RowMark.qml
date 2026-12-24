import QtQuick
import qs

// What lies under a row that is chosen or under the pointer. On a tile the light in the
// corner has the colour of the mark, which a hairline tells apart anywhere: a lighter fill
// would leave the quiet text of the row under 4.5:1.
Rectangle {
    property bool onTile: true

    border.width: onTile && Spec.lit && Qt.colorEqual(color, Livery.bgHover) ? Spec.line : 0
    border.color: Livery.lineDefault
}

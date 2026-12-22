import QtQuick
import qs
import qs.kit

// A page of samples, three across.
Item {
    id: root

    default property alias samples: grid.data
    property int columns: width > 1100 ? 3 : 2
    readonly property real cell: (width - 2 * Livery.spaceSection - (columns - 1) * Livery.spaceGroup) / columns

    implicitHeight: grid.height + 2 * Livery.spaceSection

    Grid {
        id: grid
        x: Livery.spaceSection
        y: Livery.spaceSection
        columns: root.columns
        columnSpacing: Livery.spaceGroup
        rowSpacing: Livery.spaceSection
    }
}

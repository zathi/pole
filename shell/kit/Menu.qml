import QtQuick
import qs

// Actions, from what opened it. Esc gives the keyboard back.
Popover {
    id: root

    property alias model: list.model
    property alias current: list.current
    property alias empty: list.empty

    signal chosen(int index)

    padding: Spec.menuPadding
    onAboutToShow: list.reset()

    contentItem: MenuList {
        id: list
        focus: true
        onChosen: i => {
            root.close();
            root.chosen(i);
        }
        Keys.onTabPressed: root.close()
        Keys.onBacktabPressed: root.close()
    }
}

import QtQuick

// The cards of a page that draws its own. Each one says where it goes with
// `property string at`: "left", "right", or "top" and "bottom", across both columns.
// The page puts them there. What is not a card stays here.
Item {
    default property list<QtObject> all
    readonly property var cards: all.filter(one => one.at !== undefined)
}

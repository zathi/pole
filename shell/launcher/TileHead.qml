import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// What a tile's rows are.
Label {
    height: Spec.tileHead
    leftPadding: Livery.spaceIconLabel
    rightPadding: Livery.spaceIconLabel
    font.weight: Kit.Spec.partWeight
    color: Livery.textSecondary
    elide: Text.ElideRight
}

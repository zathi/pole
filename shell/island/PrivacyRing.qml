import QtQuick
import qs
import qs.kit
import qs.island

// Chalk, not a flag: it says nothing is wrong.
Ring {
    flag: Dark.textPrimary
    implicitWidth: Spec.privacyRing
    Accessible.role: Accessible.StaticText
    Accessible.name: "hiding what is yours"
}

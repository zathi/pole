import QtQuick
import Quickshell.Services.Polkit

// Pole as the session's polkit agent. Only one can be: when another is there,
// polkit says no, Quickshell writes why in the log, and Pole goes on without it.
// `pole call polkit status` says which it was.
PolkitAgent {
    path: "/org/pole/PolkitAgent"
}

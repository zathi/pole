import Quickshell.Io

// A real notification, sent the way any app sends one. Transient, so it asks not
// to be kept.
Process {
    readonly property string text: "this is how a notification arrives"

    command: ["busctl", "--user", "call", "--", "org.freedesktop.Notifications", "/org/freedesktop/Notifications",
        "org.freedesktop.Notifications", "Notify", "susssasa{sv}i", "pole", "0", "", text, "", "0", "1", "transient", "b", "true", "-1"]
}

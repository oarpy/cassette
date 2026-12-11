pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Small system switches that are not worth a service of their own.
Singleton {
    id: root

    // Night light through hyprsunset (Hyprland) or wlsunset (any wlroots).
    property bool nightLight: Config.demo
    // Keep awake: holds a systemd-inhibit lock while enabled.
    property bool caffeine: false

    function toggleNightLight() {
        nightLight = !nightLight;
    }

    function toggleCaffeine() {
        caffeine = !caffeine;
    }

    Process {
        running: root.nightLight && !Config.demo
        command: ["sh", "-c", "command -v hyprsunset >/dev/null && exec hyprsunset -t 4200 || exec wlsunset -T 4201 -t 4200"]
    }

    Process {
        running: root.caffeine && !Config.demo
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=cassette", "--why=Mantener despierto", "sleep", "infinity"]
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Backlight through brightnessctl (works without root via udev rules).
Singleton {
    id: root

    property real value: 0.62
    property bool available: false

    signal changed()

    function set(v) {
        v = Math.max(0.01, Math.min(1, v));
        value = v;
        if (available && !Config.demo)
            Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(v * 100) + "%"]);
        changed();
    }

    Process {
        running: !Config.demo
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                // device,class,current,percent%,max
                const parts = text.trim().split(",");
                if (parts.length >= 5) {
                    root.value = parseInt(parts[3]) / 100;
                    root.available = true;
                }
            }
        }
    }
}

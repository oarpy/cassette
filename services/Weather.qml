pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Current conditions from wttr.in (no API key). Refreshes every 30 minutes and
// keeps the last good value when offline.
Singleton {
    id: root

    property int temperature: 18
    property string condition: "Nublado"
    property string icon: "cloud"
    property bool available: Config.demo

    Timer {
        interval: 30 * 60 * 1000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }

    Process {
        id: fetch

        command: ["curl", "-sf", "--max-time", "8", "https://wttr.in/?format=j1&lang=es"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const c = JSON.parse(text).current_condition[0];
                    root.temperature = parseInt(c.temp_C);
                    root.condition = (c.lang_es?.[0]?.value) || c.weatherDesc[0].value;
                    const code = parseInt(c.weatherCode);
                    root.icon = code === 113 ? "sun" : code < 200 ? "cloud" : "cloud";
                    root.available = true;
                } catch (e) {}
            }
        }
    }
}

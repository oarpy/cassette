pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.config

// BlueZ default adapter.
Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    property bool demoEnabled: true

    readonly property bool enabled: Config.demo || !adapter ? demoEnabled : adapter.enabled
    readonly property int connectedCount: Config.demo ? 2 : (Bluetooth.devices?.values ?? []).filter(d => d.connected).length

    function toggle() {
        if (!Config.demo && adapter)
            adapter.enabled = !adapter.enabled;
        else
            demoEnabled = !demoEnabled;
    }
}

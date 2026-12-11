pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.config

// Battery through UPower's display device.
Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: Config.demo || (device?.isLaptopBattery ?? false)
    readonly property real level: Config.demo ? 0.82 : (device?.percentage ?? 0)
    readonly property bool charging: Config.demo ? false : device?.state === UPowerDeviceState.Charging
    readonly property int percent: Math.round(level * 100)
    readonly property string remaining: {
        const s = Config.demo ? 13200 : charging ? (device?.timeToFull ?? 0) : (device?.timeToEmpty ?? 0);
        if (!s)
            return "";
        const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60);
        return h > 0 ? `${h} h ${m} min` : `${m} min`;
    }
}

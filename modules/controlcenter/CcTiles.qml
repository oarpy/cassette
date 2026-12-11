import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services

// Quick toggles.
Grid {
    id: root

    property int limit: columns === 3 ? 9 : 8

    columns: 2
    spacing: 10

    readonly property var tiles: [
        { icon: Network.wifiEnabled ? "wifi" : "wifiOff", label: "Wi‑Fi", sub: Network.wifiEnabled ? (Network.ssid || "Sin conexión") : "Apagado", on: Network.wifiEnabled, toggle: () => Network.toggleWifi() },
        { icon: "bluetooth", label: "Bluetooth", sub: Bluetooth.enabled ? (Bluetooth.connectedCount > 0 ? Bluetooth.connectedCount + " dispositivos" : "Encendido") : "Apagado", on: Bluetooth.enabled, toggle: () => Bluetooth.toggle() },
        { icon: "vpn", label: "VPN", sub: Network.vpnActive ? Network.vpnName : "Desconectada", on: Network.vpnActive, toggle: () => Network.toggleVpn() },
        { icon: "dnd", label: "No molestar", sub: Config.dnd ? "Activado" : "Apagado", on: Config.dnd, toggle: () => Config.dnd = !Config.dnd },
        { icon: "moon", label: "Luz nocturna", sub: Toggles.nightLight ? "4200 K" : "Apagada", on: Toggles.nightLight, toggle: () => Toggles.toggleNightLight() },
        { icon: "coffee", label: "Despierto", sub: Toggles.caffeine ? "Sin suspender" : "Apagado", on: Toggles.caffeine, toggle: () => Toggles.toggleCaffeine() },
        { icon: "palette", label: "Paleta", sub: Theme.palette.name, on: Theme.dynamic, toggle: () => Theme.cyclePalette(1) },
        { icon: "layers", label: "Estilo", sub: Theme.style.name, on: false, toggle: () => Theme.cycleStyle(1) },
        { icon: "mic", label: "Micrófono", sub: Audio.micMuted ? "Silenciado" : "Activo", on: !Audio.micMuted, toggle: () => Audio.toggleMic() }
    ]

    Repeater {
        model: root.tiles.slice(0, root.limit)

        Tile {
            required property var modelData
            width: (root.width - root.spacing * (root.columns - 1)) / root.columns
            height: 70
            icon: modelData.icon
            label: modelData.label
            sub: modelData.sub
            checked: modelData.on
            onClicked: modelData.toggle()
        }
    }
}

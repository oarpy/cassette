pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Wi-Fi state from NetworkManager (nmcli) and throughput from /proc/net/dev.
Singleton {
    id: root

    property bool wifiEnabled: true
    property string ssid: Config.demo ? "Casa_5G" : ""
    property int signal: Config.demo ? 82 : 0
    property bool vpnActive: false
    property string vpnName: Config.demo ? "Oficina" : ""
    readonly property bool connected: ssid !== ""

    // bytes per second
    property real rxRate: Config.demo ? 2.4e6 : 0
    property real txRate: Config.demo ? 1.8e5 : 0
    property real lastRx: 0
    property real lastTx: 0

    function human(bps) {
        if (bps >= 1e6)
            return (bps / 1e6).toFixed(1).replace(".", ",") + " MB/s";
        if (bps >= 1e3)
            return Math.round(bps / 1e3) + " KB/s";
        return Math.round(bps) + " B/s";
    }

    function toggleWifi() {
        wifiEnabled = !wifiEnabled;
        if (!Config.demo)
            Quickshell.execDetached(["nmcli", "radio", "wifi", wifiEnabled ? "on" : "off"]);
        else
            ssid = wifiEnabled ? "Casa_5G" : "";
    }

    function toggleVpn() {
        vpnActive = !vpnActive;
        if (!Config.demo && vpnName)
            Quickshell.execDetached(["nmcli", "connection", vpnActive ? "up" : "down", vpnName]);
    }

    Timer {
        interval: 10000
        repeat: true
        running: !Config.demo
        triggeredOnStart: true
        onTriggered: {
            status.running = true;
            vpn.running = true;
        }
    }

    Process {
        id: status

        command: ["sh", "-c", "nmcli -t radio wifi; nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi | grep '^yes' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                root.wifiEnabled = lines[0] === "enabled";
                const f = (lines[1] ?? "").split(":");
                root.ssid = f.length >= 3 ? f[1] : "";
                root.signal = f.length >= 3 ? parseInt(f[2]) : 0;
            }
        }
    }

    Process {
        id: vpn

        command: ["sh", "-c", "nmcli -t -f NAME,TYPE,STATE connection show --active | grep -E ':(vpn|wireguard):' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(":");
                root.vpnActive = f.length >= 2 && f[0] !== "";
                if (root.vpnActive)
                    root.vpnName = f[0];
            }
        }
    }

    // Throughput sampling.
    Timer {
        interval: 1000
        repeat: true
        running: !Config.demo
        onTriggered: netdev.reload()
    }

    FileView {
        id: netdev

        path: "/proc/net/dev"
        printErrors: false
        onLoaded: {
            let rx = 0, tx = 0;
            for (const line of text().split("\n").slice(2)) {
                const [iface, rest] = line.split(":");
                if (!rest || iface.trim() === "lo")
                    continue;
                const f = rest.trim().split(/\s+/);
                rx += parseFloat(f[0]);
                tx += parseFloat(f[8]);
            }
            if (root.lastRx > 0) {
                root.rxRate = Math.max(0, rx - root.lastRx);
                root.txRate = Math.max(0, tx - root.lastTx);
            }
            root.lastRx = rx;
            root.lastTx = tx;
        }
    }
}

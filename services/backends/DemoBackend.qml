import QtQuick
import Quickshell
import qs.config

// Fake compositor used in demo mode and on unsupported compositors.
Scope {
    id: root

    property int current: 2

    readonly property var workspaces: {
        const out = [];
        for (let i = 1; i <= Config.workspaceCount; i++)
            out.push({ id: i, index: i, name: String(i), active: i === current, focused: i === current, occupied: i <= 3, urgent: i === 4 });
        return out;
    }

    readonly property string activeTitle: ["", "Terminal — ~/cassette", "Navegador — duxlabs.dev", "Archivos — Descargas", "", ""][current] ?? ""
    readonly property string activeAppId: ["", "wezterm", "firefox", "nautilus", "", ""][current] ?? ""

    function switchTo(index) { current = Math.max(1, Math.min(Config.workspaceCount, index)); }
    function next() { switchTo(current % Config.workspaceCount + 1); }
    function previous() { switchTo(current === 1 ? Config.workspaceCount : current - 1); }
    function quit() {}
}

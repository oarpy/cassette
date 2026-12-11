pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Compositor facade. Modules only talk to this object; the concrete backend is
// picked at startup and lazily loaded, so Hyprland's module is never touched on
// Umbriel and vice versa.
//
// Backend contract (see backends/*.qml):
//   workspaces: [{ id, index, name, active, focused, occupied, urgent }]
//   activeTitle, activeAppId: string
//   switchTo(index), next(), previous(), quit()
Singleton {
    id: root

    readonly property string backend: {
        if (Config.demo)
            return "demo";
        if (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"))
            return "hyprland";
        const desktop = (Quickshell.env("XDG_CURRENT_DESKTOP") || "").toLowerCase();
        if (Quickshell.env("UMBRIEL_SOCKET") || desktop.includes("umbriel"))
            return "umbriel";
        return "demo";
    }

    readonly property var impl: hyprland.item ?? umbriel.item ?? demo.item
    readonly property var workspaces: impl?.workspaces ?? []
    readonly property string activeTitle: impl?.activeTitle ?? ""
    readonly property string activeAppId: impl?.activeAppId ?? ""
    readonly property int activeIndex: {
        const ws = workspaces.find(w => w.focused) ?? workspaces.find(w => w.active);
        return ws ? ws.index : 1;
    }

    function switchTo(index) { impl?.switchTo(index); }
    function next() { impl?.next(); }
    function previous() { impl?.previous(); }
    function quit() { impl?.quit(); }

    LazyLoader {
        id: hyprland
        active: root.backend === "hyprland"
        source: Qt.resolvedUrl("backends/HyprlandBackend.qml")
    }

    LazyLoader {
        id: umbriel
        active: root.backend === "umbriel"
        source: Qt.resolvedUrl("backends/UmbrielBackend.qml")
    }

    LazyLoader {
        id: demo
        active: root.backend === "demo"
        source: Qt.resolvedUrl("backends/DemoBackend.qml")
    }
}

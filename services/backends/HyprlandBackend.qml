import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

// Hyprland backend, built on Quickshell.Hyprland's live IPC models.
Scope {
    id: root

    readonly property var workspaces: {
        const list = Hyprland.workspaces.values.filter(w => w.id > 0);
        const focusedId = Hyprland.focusedWorkspace?.id ?? 1;
        const count = Math.max(Config.workspaceCount, focusedId, ...list.map(w => w.id));
        const out = [];
        for (let i = 1; i <= count; i++) {
            const w = list.find(x => x.id === i);
            out.push({
                id: i,
                index: i,
                name: w?.name ?? String(i),
                active: w?.active ?? false,
                focused: i === focusedId,
                occupied: (w?.toplevels?.values?.length ?? 0) > 0,
                urgent: w?.urgent ?? false
            });
        }
        return out;
    }

    readonly property string activeTitle: Hyprland.activeToplevel?.title ?? ToplevelManager.activeToplevel?.title ?? ""
    readonly property string activeAppId: ToplevelManager.activeToplevel?.appId ?? ""

    function switchTo(index) {
        Hyprland.dispatch("workspace " + index);
    }

    function next() {
        Hyprland.dispatch("workspace e+1");
    }

    function previous() {
        Hyprland.dispatch("workspace e-1");
    }

    function quit() {
        Hyprland.dispatch("exit");
    }
}

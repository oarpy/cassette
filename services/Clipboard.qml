pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Clipboard history through cliphist (wl-paste --watch cliphist store).
Singleton {
    id: root

    property var items: Config.demo ? [
        { id: "5", text: "git push origin feat/quickshell-themes" },
        { id: "4", text: "#A1D39A" },
        { id: "3", text: "[[ binary data 1440x900 png ]]" },
        { id: "2", text: "https://docs.noctalia.dev/umbriel/ipc/" },
        { id: "1", text: "surfaceContainerHigh → chipSurface" }
    ] : []

    function refresh() {
        if (!Config.demo)
            list.running = true;
    }

    function copy(item) {
        if (!Config.demo)
            Quickshell.execDetached(["sh", "-c", "cliphist decode '" + item.id + "' | wl-copy"]);
    }

    function remove(item) {
        items = items.filter(i => i.id !== item.id);
        if (!Config.demo)
            Quickshell.execDetached(["sh", "-c", "printf '%s\\t%s' '" + item.id + "' | cliphist delete"]);
    }

    Process {
        id: list

        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.items = text.split("\n").filter(l => l.includes("\t")).slice(0, 60).map(l => {
                    const tab = l.indexOf("\t");
                    return { id: l.slice(0, tab), text: l.slice(tab + 1) };
                });
            }
        }
    }
}

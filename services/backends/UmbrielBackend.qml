import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Umbriel backend.
//
// Umbriel speaks JSON lines over a UNIX socket ($UMBRIEL_SOCKET, falling back
// to $XDG_RUNTIME_DIR/umbriel-$WAYLAND_DISPLAY.sock). We keep one subscription
// open for the "workspaces" and "windows" families (full snapshots, throttled by
// the compositor) and send actions through the `umbriel msg` CLI.
//
// Field names are read defensively because the snapshot schema is still young.
Scope {
    id: root

    readonly property string socketPath: Quickshell.env("UMBRIEL_SOCKET")
        || ((Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/umbriel-" + (Quickshell.env("WAYLAND_DISPLAY") || "wayland-1") + ".sock")

    property var rawWorkspaces: []
    property var rawWindows: []

    readonly property string focusedOutput: (rawWorkspaces.find(w => w.focused) ?? {}).output ?? ""

    readonly property var workspaces: rawWorkspaces
        .filter(w => !focusedOutput || !w.output || w.output === focusedOutput)
        .map((w, i) => ({
            id: w.id ?? w.stable_id ?? w.name ?? i,
            index: w.index ?? w.idx ?? w.position ?? i + 1,
            name: w.name ?? w.display_name ?? String(i + 1),
            active: w.active ?? w.visible ?? false,
            focused: w.focused ?? false,
            occupied: (w.window_count ?? w.windows?.length ?? 0) > 0,
            urgent: !!w.urgent
        }))
        .sort((a, b) => a.index - b.index)

    readonly property var focusedWindow: rawWindows.find(w => w.focused) ?? null
    readonly property string activeTitle: focusedWindow?.title ?? ToplevelManager.activeToplevel?.title ?? ""
    readonly property string activeAppId: focusedWindow?.app_id ?? focusedWindow?.appId ?? ToplevelManager.activeToplevel?.appId ?? ""

    function handle(line) {
        let msg;
        try {
            msg = JSON.parse(line);
        } catch (e) {
            return;
        }
        if (msg.err)
            console.warn("cassette/umbriel:", msg.err);
        else if (msg.event === "workspaces")
            rawWorkspaces = msg.data ?? [];
        else if (msg.event === "windows")
            rawWindows = msg.data ?? [];
    }

    function msg(args) {
        Quickshell.execDetached(["umbriel", "msg"].concat(args));
    }

    function switchTo(index) { msg(["workspace-switch", "--index", String(index)]); }
    function next() { msg(["workspace-next"]); }
    function previous() { msg(["workspace-previous"]); }
    function quit() { msg(["session-quit"]); }

    Socket {
        id: events

        path: root.socketPath
        connected: true
        onConnectedChanged: {
            if (connected) {
                write('{"cmd":"subscribe","events":["workspaces","windows"]}\n');
                flush();
            }
        }

        parser: SplitParser {
            onRead: line => root.handle(line)
        }
    }

    // Reconnect if the compositor restarts.
    Timer {
        interval: 2000
        repeat: true
        running: !events.connected
        onTriggered: events.connected = true
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.theme

// Keeps the greetd greeter dressed like the desktop.
//
// The greeter runs as its own user and cannot read ~/.config, so the
// installer (scripts/greeter-install.sh) creates a theme directory owned by
// you under /var/lib/cassette-greeter. Whenever the style, palette or
// wallpaper change, this copies there what the login screen needs: a trimmed
// config.json, the matugen palette and the wallpaper image. No root needed.
// Without that directory it stays idle.
Singleton {
    id: root

    readonly property string themeDir: Quickshell.env("CASSETTE_GREETER_THEME") || "/var/lib/cassette-greeter/theme"
    property bool installed: false
    property string lastSync: ""

    // Everything the greeter's look depends on; any change schedules a sync.
    readonly property string fingerprint: JSON.stringify([
        Config.style, Config.palette, Config.wallpaperMode, Config.wallpaper,
        Config.clock24h, Config.showSeconds, Config.animationSpeed, Config.reduceMotion,
        Matugen.image, Matugen.ready
    ])
    onFingerprintChanged: if (installed && Config.loaded) debounce.restart()

    // Returns false when the theme directory is not there (yet): in that case
    // it probes again, so installing the greeter with the shell running works
    // after one `ipc call cassette syncGreeter`.
    function sync() {
        if (!installed) {
            probe.running = true;
            return false;
        }
        const image = Config.wallpaperMode === "image" && Config.wallpaper !== "";
        const ext = image ? (Config.wallpaper.split(".").pop() || "png") : "";
        const wallpaper = image ? root.themeDir + "/wallpaper." + ext : "";
        copier.command = ["sh", "-c", `set -e
cd "$1"
rm -f wallpaper.*
[ -n "$2" ] && cp -f "$2" "$3"
if [ -f "$4" ]; then cp -f "$4" matugen.json; else rm -f matugen.json; fi
chmod a+r ./* 2>/dev/null || true`, "cassette-sync", root.themeDir, image ? Config.wallpaper : "", wallpaper, Matugen.path];
        copier.pending = JSON.stringify({
            style: Config.style,
            palette: Config.palette,
            wallpaperMode: image ? "image" : "decor",
            wallpaper: wallpaper,
            clock24h: Config.clock24h,
            showSeconds: Config.showSeconds,
            animationSpeed: Config.animationSpeed,
            reduceMotion: Config.reduceMotion,
            welcomeDone: true
        }, null, 4) + "\n";
        copier.running = true;
        return true;
    }

    Timer {
        id: debounce
        interval: 1500
        onTriggered: root.sync()
    }

    // Is there a theme directory we may write to?
    Process {
        id: probe

        running: true
        command: ["test", "-w", root.themeDir]
        onExited: code => {
            root.installed = code === 0;
            if (root.installed)
                debounce.restart();
        }
    }

    Process {
        id: copier

        property string pending: ""
        onExited: code => {
            if (code !== 0) {
                console.warn("cassette: no pude sincronizar el greeter en", root.themeDir);
                return;
            }
            out.setText(pending);
            root.lastSync = new Date().toLocaleTimeString(Qt.locale("es_ES"), "HH:mm");
        }
    }

    FileView {
        id: out
        path: root.themeDir + "/config.json"
        printErrors: false
    }
}

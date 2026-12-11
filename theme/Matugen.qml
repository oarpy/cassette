pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Material You colours extracted from the wallpaper with matugen.
//
// The scheme lives in $CASSETTE_CACHE_DIR/matugen.json as
//   { "image": "...", "dark": { role: "#rrggbb" }, "light": { ... } }
// It is produced by `generate()` (matugen --json) or by the bundled matugen
// template (matugen/templates/cassette.json), so running matugen by hand from a
// wallpaper script also updates the shell live.
Singleton {
    id: root

    readonly property string path: Config.cacheDir + "/matugen.json"
    property var dark: ({})
    property var light: ({})
    property string image: ""
    readonly property bool ready: dark.primary !== undefined
    readonly property bool busy: proc.running
    property string scheme: "scheme-tonal-spot"

    signal generated()

    function generate(imagePath) {
        if (!imagePath)
            return;
        proc.image = imagePath;
        proc.command = ["matugen", "image", imagePath, "--json", "hex", "--dry-run", "-t", root.scheme, "--source-color-index", "0"];
        proc.running = true;
    }

    function parse(text) {
        try {
            const data = JSON.parse(text);
            if (!data.dark)
                return;
            root.dark = data.dark;
            root.light = data.light || data.dark;
            root.image = data.image || "";
        } catch (e) {
            console.warn("cassette: invalid matugen cache", e);
        }
    }

    FileView {
        id: cache

        path: root.path
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse(text())
    }

    Process {
        id: proc

        property string image: ""

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const colors = JSON.parse(text).colors;
                    const out = { image: proc.image, dark: {}, light: {} };
                    for (const role in colors) {
                        out.dark[role] = colors[role].dark.color;
                        out.light[role] = colors[role].light.color;
                    }
                    cache.setText(JSON.stringify(out, null, 2));
                    root.parse(JSON.stringify(out));
                    root.generated();
                } catch (e) {
                    console.warn("cassette: matugen failed", e);
                }
            }
        }
    }
}

pragma Singleton

import QtQuick
import Quickshell

// Bundled OFL fonts (assets/fonts). Loading them here means every style looks
// the same on any machine, whether or not the user has the families installed.
Singleton {
    id: root

    readonly property string dir: "file://" + Quickshell.shellDir + "/assets/fonts/"

    readonly property string robotoFlex: robotoFlexLoader.name || "Roboto"
    readonly property string fredoka: fredokaLoader.name || "sans-serif"
    readonly property string nunito: nunitoLoader.name || "sans-serif"
    readonly property string jakarta: jakartaLoader.name || "sans-serif"
    readonly property string archivo: archivoLoader.name || "sans-serif"
    readonly property string plexMono: plexMonoLoader.name || "monospace"
    readonly property string vt323: vt323Loader.name || "monospace"
    readonly property string michroma: michromaLoader.name || "sans-serif"
    readonly property string exo2: exo2Loader.name || "sans-serif"
    readonly property string pressStart: pressStartLoader.name || "monospace"
    readonly property string pixelify: pixelifyLoader.name || "monospace"
    readonly property string manrope: manropeLoader.name || "sans-serif"

    FontLoader { id: robotoFlexLoader; source: root.dir + "RobotoFlex.ttf" }
    FontLoader { id: fredokaLoader; source: root.dir + "Fredoka.ttf" }
    FontLoader { id: nunitoLoader; source: root.dir + "Nunito.ttf" }
    FontLoader { id: jakartaLoader; source: root.dir + "PlusJakartaSans.ttf" }
    FontLoader { id: archivoLoader; source: root.dir + "Archivo.ttf" }
    FontLoader { id: plexMonoLoader; source: root.dir + "IBMPlexMono-Regular.ttf" }
    FontLoader { source: root.dir + "IBMPlexMono-SemiBold.ttf" }
    FontLoader { id: vt323Loader; source: root.dir + "VT323-Regular.ttf" }
    FontLoader { id: michromaLoader; source: root.dir + "Michroma-Regular.ttf" }
    FontLoader { id: exo2Loader; source: root.dir + "Exo2.ttf" }
    FontLoader { id: pressStartLoader; source: root.dir + "PressStart2P-Regular.ttf" }
    FontLoader { id: pixelifyLoader; source: root.dir + "PixelifySans.ttf" }
    FontLoader { id: manropeLoader; source: root.dir + "Manrope.ttf" }
}

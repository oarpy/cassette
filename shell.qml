//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1

import QtQuick
import Quickshell
import qs.config
import qs.theme
import qs.theme.base
import qs.services
import qs.modules.wallpaper
import qs.modules.bar
import qs.modules.dock
import qs.modules.launcher
import qs.modules.controlcenter
import qs.modules.notifications
import qs.modules.osd
import qs.modules.lock
import qs.modules.settings
import qs.modules.welcome
import qs.ipc

// cassette — a themeable Quickshell desktop shell.
//
// Layers, bottom to top: wallpaper + desktop widgets, bar and dock,
// notification popups and OSD, launcher and control center overlays, the lock
// screen, the settings window and the first-run welcome wizard. See AGENTS.md for the architecture.
ShellRoot {
    // Touch the font singleton early so every family is registered before the
    // first frame.
    readonly property string fontsReady: Fonts.robotoFlex
    // Start mirroring the look to the greetd greeter (idle if not installed).
    readonly property bool greeterSync: GreeterSync.installed

    Wallpaper {}
    Bar {}
    Dock {}
    NotificationPopups {}
    Osd {}
    Launcher {}
    ControlCenter {}
    LockScreen {}
    SettingsWindow {}
    Welcome {}
    Ipc {}
}

pragma Singleton

import QtQuick
import Quickshell

// Which overlay is open. Opening one closes the others so the shell never
// stacks conflicting popups.
Singleton {
    id: root

    property bool launcher: false
    property bool controlCenter: false
    property bool settings: false
    property string launcherTab: "apps"   // apps | clipboard
    property string settingsPage: "style"

    function closeAll() {
        launcher = false;
        controlCenter = false;
    }

    function toggleLauncher(tab) {
        const open = !launcher || (tab && tab !== launcherTab);
        closeAll();
        launcherTab = tab || "apps";
        launcher = open;
    }

    function toggleControlCenter() {
        const open = !controlCenter;
        closeAll();
        controlCenter = open;
    }

    function openSettings(page) {
        closeAll();
        if (page)
            settingsPage = page;
        settings = true;
    }
}

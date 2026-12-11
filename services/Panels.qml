pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Which overlay is open. Opening one closes the others so the shell never
// stacks conflicting popups.
Singleton {
    id: root

    property bool launcher: false
    property bool controlCenter: false
    property bool settings: false
    property string launcherTab: "apps"   // apps | clipboard
    property string settingsPage: "style"

    // First-run wizard. Opens by itself until the user finishes or skips it.
    property bool welcome: false
    property int welcomeStep: 0
    readonly property int welcomeSteps: 6

    // Decided once, after the config file is read: before that welcomeDone
    // still holds its default and every start would look like a first run.
    property bool welcomeChecked: false

    function checkFirstRun() {
        if (welcomeChecked || !Config.loaded)
            return;
        welcomeChecked = true;
        welcome = !Config.welcomeDone;
    }

    Component.onCompleted: checkFirstRun()

    Connections {
        target: Config
        function onLoadedChanged() { root.checkFirstRun(); }
    }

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

    function openWelcome(step) {
        closeAll();
        settings = false;
        welcomeStep = Math.max(0, Math.min(welcomeSteps - 1, step || 0));
        welcome = true;
    }

    // Finishing or skipping both mark the wizard as seen.
    function finishWelcome() {
        welcome = false;
        Config.welcomeDone = true;
    }

    function openSettings(page) {
        closeAll();
        if (page)
            settingsPage = page;
        settings = true;
    }
}

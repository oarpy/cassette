pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Session and power actions.
Singleton {
    id: root

    property bool locked: false

    function lock() {
        Panels.closeAll();
        locked = true;
    }

    function run(cmd) {
        if (Config.demo) {
            console.info("cassette (demo):", cmd.join(" "));
            return;
        }
        Quickshell.execDetached(cmd);
    }

    function suspend() { lock(); run(["systemctl", "suspend"]); }
    function reboot() { run(["systemctl", "reboot"]); }
    function poweroff() { run(["systemctl", "poweroff"]); }
    function rebootFirmware() { run(["systemctl", "reboot", "--firmware-setup"]); }
    function logout() { Config.demo ? console.info("cassette (demo): logout") : Compositor.quit(); }
}

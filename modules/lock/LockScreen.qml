import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// ext-session-lock. The lock surface is created on every screen; unlocking
// plays the exit animation before the session lock is released.
Scope {
    id: root

    property bool unlocking: false

    function finishUnlock() {
        unlocking = false;
        Power.locked = false;
    }

    WlSessionLock {
        id: lock

        locked: Power.locked

        WlSessionLockSurface {
            color: "black"

            LockContent {
                anchors.fill: parent
                exiting: root.unlocking
                onUnlocked: root.unlocking = true
                onExitFinished: root.finishUnlock()
            }
        }
    }
}

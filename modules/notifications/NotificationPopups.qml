import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.theme
import qs.services
import qs.modules.common

// Toast notifications: slide in from the edge, stack with a reflow, time out
// with a visible progress bar, swipe away.
Scope {
    PanelWindow {
        id: win

        screen: Quickshell.screens[0]
        visible: Notifs.popups.length > 0 || list.count > 0
        color: "transparent"
        anchors {
            top: Theme.barPosition !== "bottom"
            bottom: Theme.barPosition === "bottom"
            right: true
        }
        margins {
            top: 10
            bottom: 10
            right: 12
        }
        implicitWidth: 400
        implicitHeight: Math.max(1, list.contentHeight + 20)
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cassette-notifications"

        ListView {
            id: list

            anchors.fill: parent
            anchors.margins: 10
            spacing: 10
            interactive: false
            model: Notifs.popups
            verticalLayoutDirection: Theme.barPosition === "bottom" ? ListView.BottomToTop : ListView.TopToBottom

            add: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.normal }
                    NumberAnimation { property: "x"; from: 420; to: 0; duration: Theme.slow; easing.type: Theme.easing === Easing.Linear ? Easing.OutCubic : Theme.easing; easing.overshoot: Theme.overshoot }
                }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Theme.normal; easing.type: Easing.OutBack }
            }
            remove: Transition {
                NumberAnimation { property: "opacity"; to: 0; duration: Theme.fast }
            }

            delegate: NotificationCard {
                required property var modelData
                width: list.width
                entry: modelData
                popup: true
                timeout: Config.popupTimeout * 1000
                onDismissed: Notifs.dismissPopup(modelData.uid)
            }
        }
    }
}

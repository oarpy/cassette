import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services
import qs.modules.common

// Notification history with animated insert/remove/reflow.
Column {
    id: root

    property real maxHeight: 220

    spacing: 8

    Row {
        width: parent.width

        Txt {
            width: parent.width - clear.width
            role: "title"
            text: Notifs.count > 0 ? "Notificaciones · " + Notifs.count : "Sin notificaciones"
            anchors.verticalCenter: parent.verticalCenter
        }
        Btn {
            id: clear
            visible: Notifs.count > 0
            text: "Borrar todo"
            variant: "tonal"
            height: 34
            onClicked: Notifs.clear()
        }
    }

    ListView {
        width: parent.width
        height: Math.min(root.maxHeight, contentHeight)
        clip: true
        spacing: 8
        model: Notifs.history
        boundsBehavior: Flickable.StopAtBounds

        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.normal }
            NumberAnimation { property: "x"; from: 40; to: 0; duration: Theme.normal; easing.type: Easing.OutBack }
        }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.normal; easing.type: Easing.OutCubic }
        }

        delegate: NotificationCard {
            required property var modelData
            width: ListView.view.width
            entry: modelData
            showActions: false
            onDismissed: Notifs.remove(modelData.uid)
        }
    }
}

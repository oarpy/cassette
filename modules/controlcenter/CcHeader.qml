import QtQuick
import qs.theme
import qs.components
import qs.services

Item {
    implicitHeight: 56

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Txt {
            role: "headline"
            font.pixelSize: Math.round(34 * Math.max(0.7, Theme.style.displayScale))
            text: Time.time
        }
        Txt {
            role: "label"
            color: Theme.textMuted
            text: Time.dateShort + (Battery.available ? " · " + Battery.percent + "%" + (Battery.remaining ? " · " + Battery.remaining : "") : "")
        }
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        IconBtn { icon: "lock"; tooltip: "Bloquear"; onClicked: Power.lock() }
        IconBtn { icon: "settings"; tooltip: "Ajustes"; onClicked: Panels.openSettings("style") }
        IconBtn { icon: "power"; tooltip: "Energía"; variant: "filled"; onClicked: powerMenu.open = !powerMenu.open }
    }

    // Inline power menu that unfolds under the header.
    PowerMenu {
        id: powerMenu
        anchors.top: parent.bottom
        anchors.topMargin: 8
        anchors.right: parent.right
        z: 10
    }
}

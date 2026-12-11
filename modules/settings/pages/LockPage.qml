import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings
import qs.services

Column {
    spacing: 22

    PageHeader {
        width: parent.width
        title: "Bloqueo"
        sub: "La pantalla de bloqueo usa ext-session-lock y PAM («login»)."
    }

    Section {
        width: parent.width

        SettingRow {
            label: "Reproductor en el bloqueo"
            Toggle { checked: Config.lockShowMedia; onToggled: v => Config.lockShowMedia = v }
        }
        SettingRow {
            label: "Resumen de notificaciones"
            Toggle { checked: Config.lockShowNotifications; onToggled: v => Config.lockShowNotifications = v }
        }
        SettingRow {
            label: "Probar ahora"
            sub: "Bloquea la sesión."
            Btn { text: "Bloquear"; icon: "lock"; onClicked: { Panels.settings = false; Power.lock(); } }
        }
    }
}

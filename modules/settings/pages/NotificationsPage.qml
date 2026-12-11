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
        title: "Notificaciones"
        sub: "Ventanas emergentes, No molestar e historial."
    }

    Section {
        width: parent.width

        SettingRow {
            label: "No molestar"
            sub: "Solo las urgentes aparecen en pantalla."
            Toggle { checked: Config.dnd; onToggled: v => Config.dnd = v }
        }
        SettingRow {
            label: "Tiempo en pantalla"
            sub: Config.popupTimeout + " s"
            Slider {
                width: 260
                value: (Config.popupTimeout - 2) / 13
                onMoved: v => Config.popupTimeout = Math.round(2 + v * 13)
            }
        }
        SettingRow {
            label: "Probar"
            sub: "Envía notificaciones de ejemplo."
            Row {
                spacing: 8
                Btn { text: "Mensaje"; variant: "tonal"; onClicked: Notifs.demo("message") }
                Btn { text: "Calendario"; variant: "tonal"; onClicked: Notifs.demo("calendar") }
                Btn { text: "Urgente"; onClicked: Notifs.demo("system") }
            }
        }
        SettingRow {
            label: "Historial"
            sub: Notifs.count + " guardadas"
            Btn { text: "Borrar"; variant: "outline"; onClicked: Notifs.clear() }
        }
    }
}

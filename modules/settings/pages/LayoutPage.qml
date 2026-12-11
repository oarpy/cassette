import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings

Column {
    spacing: 22

    PageHeader {
        width: parent.width
        title: "Barra y dock"
        sub: "Por defecto cada estilo decide dónde va la barra; podés fijarla vos."
    }

    Section {
        width: parent.width
        title: "Barra"

        SettingRow {
            label: "Posición"
            Segmented {
                width: 380
                options: [{ value: "auto", label: "Del estilo" }, { value: "top", label: "Arriba" }, { value: "bottom", label: "Abajo" }, { value: "left", label: "Izquierda" }]
                current: Config.barPosition
                onSelected: v => Config.barPosition = v
            }
        }
        SettingRow {
            label: "Espacios de trabajo"
            sub: Config.workspaceCount + " siempre visibles"
            Slider {
                width: 260
                value: (Config.workspaceCount - 3) / 7
                onMoved: v => Config.workspaceCount = Math.round(3 + v * 7)
            }
        }
        SettingRow {
            label: "Mostrar segundos"
            Toggle { checked: Config.showSeconds; onToggled: v => Config.showSeconds = v }
        }
        SettingRow {
            label: "Formato de 24 horas"
            Toggle { checked: Config.clock24h; onToggled: v => Config.clock24h = v }
        }
    }

    Section {
        width: parent.width
        title: "Dock y escritorio"

        SettingRow {
            label: "Dock"
            sub: Theme.style.dock ? "Se oculta solo si la barra está abajo." : "Este estilo usa la barra inferior como barra de tareas."
            Toggle { checked: Config.dockEnabled; onToggled: v => Config.dockEnabled = v }
        }
        SettingRow {
            label: "Tamaño de los iconos"
            sub: Config.dockIconSize + " px"
            Slider {
                width: 260
                value: (Config.dockIconSize - 36) / 36
                onMoved: v => Config.dockIconSize = Math.round(36 + v * 36)
            }
        }
        SettingRow {
            label: "Widgets de escritorio"
            sub: "Reloj, fecha, clima y reproductor sobre el fondo."
            Toggle { checked: Config.desktopWidgets; onToggled: v => Config.desktopWidgets = v }
        }
    }
}

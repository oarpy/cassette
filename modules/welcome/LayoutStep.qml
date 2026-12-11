import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common

Step {
    id: step

    eyebrow: "Paso 3 · Disposición"
    title: "Acomodá el escritorio"
    sub: "Cada estilo trae su disposición, pero estas cosas las decidís vos."

    Row {
        id: cols

        width: parent.width
        spacing: 18

        Section {
            width: (cols.width - cols.spacing) / 2
            title: "Barra y dock"
            opacity: step.at(3)
            transform: Translate { y: Theme.px(18 * (1 - step.at(3))) }

            SettingRow {
                label: "Posición de la barra"
                stacked: true
                Segmented {
                    width: parent.width
                    options: [{ value: "auto", label: "Del estilo" }, { value: "top", label: "Arriba" }, { value: "bottom", label: "Abajo" }, { value: "left", label: "Izquierda" }]
                    current: Config.barPosition
                    onSelected: v => Config.barPosition = v
                }
            }
            SettingRow {
                label: "Dock"
                sub: Theme.style.dock ? "Se oculta si la barra está abajo." : "Este estilo usa la barra inferior como barra de tareas."
                Toggle { checked: Config.dockEnabled; onToggled: v => Config.dockEnabled = v }
            }
            SettingRow {
                label: "Widgets de escritorio"
                sub: "Reloj, clima y reproductor sobre el fondo."
                Toggle { checked: Config.desktopWidgets; onToggled: v => Config.desktopWidgets = v }
            }
        }

        Section {
            width: (cols.width - cols.spacing) / 2
            title: "Reloj y movimiento"
            opacity: step.at(4)
            transform: Translate { y: Theme.px(18 * (1 - step.at(4))) }

            SettingRow {
                label: "Velocidad de las animaciones"
                stacked: true
                Segmented {
                    width: parent.width
                    options: [{ value: 0.75, label: "Pausada" }, { value: 1, label: "Normal" }, { value: 1.5, label: "Ágil" }]
                    current: Config.animationSpeed
                    onSelected: v => Config.animationSpeed = v
                }
            }
            SettingRow {
                label: "Reducir movimiento"
                sub: "Apaga las animaciones en todo el shell."
                Toggle { checked: Config.reduceMotion; onToggled: v => Config.reduceMotion = v }
            }
            SettingRow {
                label: "Formato de 24 horas"
                sub: Config.clock24h ? "14:32" : "2:32 p. m."
                Toggle { checked: Config.clock24h; onToggled: v => Config.clock24h = v }
            }
        }
    }
}

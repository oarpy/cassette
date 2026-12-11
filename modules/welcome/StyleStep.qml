import QtQuick
import qs.theme
import qs.modules.common

Step {
    id: step

    eyebrow: "Paso 1 · Estilo"
    title: "Elegí un estilo"
    sub: "Se aplica al instante: mirá cómo cambia todo detrás de esta ventana. Más adelante lo cambiás desde Ajustes o con Super + Shift + S."

    Grid {
        id: grid

        width: parent.width
        columns: 4
        spacing: 14

        Repeater {
            model: Theme.styles

            StyleCard {
                required property var modelData
                required property int index

                style: modelData
                compact: true
                width: (grid.width - grid.spacing * 3) / 4
                height: implicitHeight
                opacity: step.at(3 + index * 0.6)
                transform: Translate { y: Theme.px(22 * (1 - step.at(3 + index * 0.6))) }
            }
        }
    }
}

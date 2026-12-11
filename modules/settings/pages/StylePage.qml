import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings

// Style gallery. Each card previews the style with its own first palette and
// display font, independent of the active theme.
Column {
    id: root

    spacing: 20

    PageHeader {
        width: parent.width
        title: "Estilo"
        sub: "Cada estilo cambia formas, tipografía, disposición y movimiento. Los colores se reparten en paletas."
    }

    Grid {
        id: grid

        width: parent.width
        columns: 2
        spacing: 16

        Repeater {
            model: Theme.styles

            StyleCard {
                required property var modelData
                style: modelData
                width: (grid.width - grid.spacing) / 2
                height: implicitHeight
            }
        }
    }
}

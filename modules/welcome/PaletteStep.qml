import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common

Step {
    id: step

    eyebrow: "Paso 2 · Colores"
    title: "Ahora, los colores"
    sub: "Cada estilo trae cuatro paletas propias. Si elegís una imagen de fondo, matugen saca de ahí la paleta «Dinámica»."

    Column {
        width: parent.width
        spacing: 22

        Row {
            id: swatches

            width: parent.width
            spacing: 12

            Repeater {
                model: Theme.paletteChoices

                PaletteSwatch {
                    required property var modelData
                    required property int index

                    entry: modelData
                    width: (swatches.width - swatches.spacing * 4) / 5
                    height: 128
                    opacity: step.at(3 + index * 0.6)
                    transform: Translate { y: Theme.px(18 * (1 - step.at(3 + index * 0.6))) }
                }
            }
        }

        Column {
            width: parent.width
            spacing: 12
            opacity: step.at(7)
            transform: Translate { y: Theme.px(18 * (1 - step.at(7))) }

            Row {
                width: parent.width
                spacing: 16

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    role: "title"
                    text: "Fondo de pantalla"
                }

                Segmented {
                    width: 280
                    options: [{ value: "decor", label: "Del estilo" }, { value: "image", label: "Imagen" }]
                    current: Config.wallpaperMode
                    onSelected: v => Config.wallpaperMode = v
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    role: "label"
                    color: Theme.textMuted
                    text: Matugen.busy ? "Generando colores…" : picker.count === 0 ? "No hay imágenes en " + Config.wallpaperDir.replace(Config.home, "~") : ""
                }
            }

            WallpaperPicker {
                id: picker

                width: parent.width
                thumbWidth: 128
            }
        }
    }
}

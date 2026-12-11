import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings

// Four curated palettes for the active style plus the dynamic one generated
// from the wallpaper with matugen.
Column {
    id: root

    spacing: 22

    PageHeader {
        width: parent.width
        title: "Paleta y fondo"
        sub: "Cada estilo trae cuatro paletas propias. «Dinámica» toma los colores del fondo de pantalla con matugen y los traduce al lenguaje del estilo."
    }

    Grid {
        id: grid

        width: parent.width
        columns: 5
        spacing: 12

        Repeater {
            model: Theme.paletteChoices

            PaletteSwatch {
                required property var modelData
                entry: modelData
                width: (grid.width - grid.spacing * 4) / 5
                height: implicitHeight
            }
        }
    }

    Section {
        width: parent.width
        title: "Fondo de pantalla"

        SettingRow {
            label: "Qué se dibuja de fondo"
            sub: "La decoración animada del estilo o una imagen tuya."
            Segmented {
                width: 300
                options: [{ value: "decor", label: "Decoración" }, { value: "image", label: "Imagen" }]
                current: Config.wallpaperMode
                onSelected: v => Config.wallpaperMode = v
            }
        }

        SettingRow {
            label: "Esquema de matugen"
            sub: Matugen.busy ? "Generando colores…" : Matugen.ready ? "Último fondo: " + (Matugen.image.split("/").pop() || "—") : "Elegí una imagen para generar la paleta dinámica."
            Segmented {
                width: 360
                options: [{ value: "scheme-tonal-spot", label: "Tonal" }, { value: "scheme-expressive", label: "Expresivo" }, { value: "scheme-fidelity", label: "Fiel" }, { value: "scheme-rainbow", label: "Arcoíris" }]
                current: Matugen.scheme
                onSelected: v => {
                    Matugen.scheme = v;
                    if (Matugen.image)
                        Matugen.generate(Matugen.image);
                }
            }
        }

        SettingRow {
            label: "Imágenes en " + Config.wallpaperDir.replace(Config.home, "~")
            sub: picker.count === 0 ? "No hay imágenes en esa carpeta." : "Tocá una para usarla como fondo y generar la paleta."
            stacked: picker.count > 0

            WallpaperPicker {
                id: picker
                width: parent.width
            }
        }
    }
}

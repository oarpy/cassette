import QtQuick
import Qt.labs.folderlistmodel
import qs.config
import qs.theme
import qs.components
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
            model: Theme.style.palettes.map((p, i) => ({ id: String(i), pal: p, name: p.name }))
                .concat([{ id: "dynamic", pal: Matugen.ready ? Theme.style.fromMaterial(Theme.style.dynamicDark ? Matugen.dark : Matugen.light, Theme.style.palettes[0]) : null, name: "Dinámica" }])

            Item {
                id: sw

                required property var modelData
                readonly property bool current: Config.palette === modelData.id
                readonly property bool usable: modelData.pal !== null

                width: (grid.width - grid.spacing * 4) / 5
                height: 150
                opacity: usable ? 1 : 0.55
                scale: mouse.pressed ? 0.95 : 1
                Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }

                Surface {
                    anchors.fill: parent
                    level: sw.current ? "accent" : "high"
                    elevated: false

                    Column {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        Grid {
                            columns: 2
                            spacing: 4
                            Repeater {
                                model: sw.modelData.pal ? [sw.modelData.pal.bg, sw.modelData.pal.surface, sw.modelData.pal.accent, sw.modelData.pal.accent2] : ["#808080", "#a0a0a0", "#c0c0c0", "#e0e0e0"]
                                Rectangle {
                                    required property string modelData
                                    width: (sw.width - 24 - 4) / 2
                                    height: 36
                                    radius: Math.min(Theme.radiusControl, 10)
                                    color: modelData
                                    border.width: 1
                                    border.color: Theme.alpha(Theme.text, 0.12)
                                }
                            }
                        }

                        Txt {
                            width: parent.width
                            role: "title"
                            font.pixelSize: Theme.fontSize("body")
                            text: sw.modelData.name
                            color: sw.current ? Theme.accentFg : Theme.text
                        }
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    cursorShape: sw.usable ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: if (sw.usable) Config.palette = sw.modelData.id
                }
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
            sub: folder.count === 0 ? "No hay imágenes en esa carpeta." : "Tocá una para usarla como fondo y generar la paleta."
            stacked: folder.count > 0

            Flow {
                width: parent.width
                spacing: 10

                Repeater {
                    model: FolderListModel {
                        id: folder
                        folder: "file://" + Config.wallpaperDir
                        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
                        showDirs: false
                    }

                    Item {
                        id: thumb

                        required property string filePath
                        readonly property bool current: Config.wallpaper === filePath

                        width: 150
                        height: 94

                        Rectangle {
                            anchors.fill: parent
                            radius: Math.min(Theme.radiusControl, 14)
                            color: Theme.surfaceLow
                            border.width: thumb.current ? 3 : 0
                            border.color: Theme.accent
                            clip: true

                            Image {
                                anchors.fill: parent
                                anchors.margins: thumb.current ? 3 : 0
                                source: "file://" + thumb.filePath
                                sourceSize: Qt.size(300, 188)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Config.wallpaper = thumb.filePath;
                                Config.wallpaperMode = "image";
                                Config.palette = "dynamic";
                                Matugen.generate(thumb.filePath);
                            }
                        }
                    }
                }
            }
        }
    }
}

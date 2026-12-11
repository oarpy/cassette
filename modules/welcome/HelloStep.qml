import QtQuick
import qs.theme
import qs.components
import qs.services

Step {
    id: step

    eyebrow: "Primer inicio"
    title: "Hola. Esto es cassette."
    sub: "Un shell para Wayland con ocho estilos que cambian en caliente. En un minuto lo dejamos a tu gusto: estilo, colores, disposición y atajos."

    readonly property string compositorText: Compositor.backend === "hyprland" ? "Hyprland detectado"
        : Compositor.backend === "umbriel" ? "Umbriel detectado"
        : "Modo demostración: no encontré Hyprland ni Umbriel"

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 56

        CassetteMark {
            anchors.verticalCenter: parent.verticalCenter
            running: step.visible
            opacity: step.at(3)
            scale: 0.82 + 0.18 * step.at(3)
            rotation: Theme.px(-6 * (1 - step.at(3)))
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            Repeater {
                model: [
                    { icon: "layers", text: "Ocho estilos, cada uno con su forma de moverse" },
                    { icon: "palette", text: "Cuatro paletas por estilo y una que sale de tu fondo" },
                    { icon: "sparkles", text: "Animaciones en todo: paneles, listas y cambios de tema" },
                    { icon: "monitor", text: step.compositorText }
                ]

                Row {
                    required property var modelData
                    required property int index

                    spacing: 14
                    opacity: step.at(4 + index)
                    transform: Translate { x: Theme.px(24 * (1 - step.at(4 + index))) }

                    Surface {
                        width: 40; height: 40
                        level: "soft"
                        elevated: false
                        radius: Math.min(Theme.radiusChip, 20)
                        Icon { anchors.centerIn: parent; name: modelData.icon; size: 20; color: Theme.accentSoftFg }
                    }

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        role: "body"
                        text: modelData.text
                    }
                }
            }
        }
    }
}

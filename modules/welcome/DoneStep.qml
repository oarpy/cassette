import QtQuick
import qs.config
import qs.theme
import qs.components

Step {
    id: step

    eyebrow: "Listo"
    title: "Todo listo."
    sub: "Cambiá lo que quieras desde Ajustes (Super + ,). Para volver a esta guía: Ajustes → Acerca de, o «qs -c cassette ipc call cassette welcome»."

    readonly property var barNames: ({ top: "arriba", bottom: "abajo", left: "a la izquierda" })

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 48

        // Celebration badge: a morphing shape in Expressive, a plain surface elsewhere.
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 168; height: 168
            opacity: step.at(3)
            scale: 0.5 + 0.5 * step.at(3)

            MorphShape {
                visible: Theme.style.morph
                anchors.fill: parent
                shape: step.active ? "sunny" : "cookie4"
                color: Theme.accent
                spin: step.visible
                spinDuration: 18000
            }

            Surface {
                visible: !Theme.style.morph
                anchors.fill: parent
                level: "accent"
                radius: Theme.snap > 0 ? 0 : Math.min(Theme.radius, 84)
            }

            Icon {
                anchors.centerIn: parent
                name: "check"
                size: 72
                strokeWidth: 3
                color: Theme.accentFg
                scale: step.at(5)
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12

            Txt {
                role: "label"
                color: Theme.textMuted
                text: "Tu escritorio"
                opacity: step.at(4)
            }

            Repeater {
                model: [
                    { icon: "layers", label: "Estilo", value: Theme.style.name },
                    { icon: "palette", label: "Paleta", value: Theme.palette.name || "Dinámica" },
                    { icon: "bar", label: "Barra", value: step.barNames[Theme.barPosition] + (Config.barPosition === "auto" ? " (del estilo)" : "") },
                    { icon: "dock", label: "Dock", value: Theme.dockVisible ? "visible" : "oculto" },
                    { icon: "motion", label: "Animaciones", value: Config.reduceMotion ? "reducidas" : "×" + Config.animationSpeed.toString().replace(".", ",") }
                ]

                Row {
                    required property var modelData
                    required property int index

                    spacing: 12
                    opacity: step.at(5 + index * 0.6)
                    transform: Translate { x: Theme.px(20 * (1 - step.at(5 + index * 0.6))) }

                    Icon { anchors.verticalCenter: parent.verticalCenter; name: modelData.icon; size: 20; color: Theme.accent }
                    Txt { anchors.verticalCenter: parent.verticalCenter; width: 120; role: "body"; color: Theme.textMuted; text: modelData.label }
                    Txt { anchors.verticalCenter: parent.verticalCenter; role: "title"; text: modelData.value }
                }
            }
        }
    }
}

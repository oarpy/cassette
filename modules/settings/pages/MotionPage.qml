import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.common
import qs.modules.settings

Column {
    id: root

    spacing: 22

    PageHeader {
        width: parent.width
        title: "Animaciones"
        sub: "Cada estilo tiene su propio movimiento: resortes, cuadros, tipeo o acolchado. Acá podés acelerarlo o apagarlo."
    }

    Section {
        width: parent.width
        title: "Velocidad"

        SettingRow {
            label: "Velocidad de las animaciones"
            sub: "×" + Config.animationSpeed.toFixed(2).replace(".", ",")
            Slider {
                width: 260
                value: (Config.animationSpeed - 0.5) / 1.5
                onMoved: v => Config.animationSpeed = Math.round((0.5 + v * 1.5) * 4) / 4
            }
        }
        SettingRow {
            label: "Reducir movimiento"
            sub: "Quita transiciones, morphing y decoraciones animadas."
            Toggle { checked: Config.reduceMotion; onToggled: v => Config.reduceMotion = v }
        }
    }

    Section {
        width: parent.width
        title: "Vista previa · " + Theme.style.name

        SettingRow {
            label: "Entrada de paneles"
            sub: ({ slide: "Desliza desde el borde", pop: "Aparece con rebote", fade: "Se funde acolchado", drop: "Cae por cuadros", type: "Se dibuja línea a línea", blur: "Se desenfoca y aclara", shine: "Escala con un destello", press: "Rebota corto desde abajo" })[Theme.enter]
            stacked: true

            Item {
                width: parent.width
                height: 150

                Reveal {
                    id: demo
                    width: 280
                    height: 120
                    anchors.centerIn: parent
                    edge: "bottom"
                    shown: true

                    Surface {
                        anchors.fill: parent
                        Column {
                            anchors.centerIn: parent
                            spacing: 10
                            Toggle { anchors.horizontalCenter: parent.horizontalCenter; checked: demo.shown }
                            Progress { width: 200; value: 0.6 }
                        }
                    }
                }

                Timer {
                    interval: 1600
                    repeat: true
                    running: root.visible
                    onTriggered: demo.shown = !demo.shown
                }
            }
        }
    }
}

import QtQuick
import qs.theme
import qs.components

// The project's mascot: a cassette tape whose reels spin while it is on
// screen. Built from Surface, so every style draws it in its own material
// (hard shadow, relief, chrome, glow…); Expressive swaps the reels for
// morphing cookie shapes and Píxel turns them in discrete frames.
Item {
    id: root

    property bool running: visible

    implicitWidth: 300
    implicitHeight: 192

    Surface {
        id: shell

        anchors.fill: parent
        level: "accent"
        elevated: true
        radius: Math.min(Theme.radius, 30)

        // Label strip.
        Rectangle {
            x: 20; y: 18
            width: parent.width - 40
            height: 40
            radius: Math.min(Theme.radiusChip, 12)
            // A paper label: the surface colour reads on every accent, even
            // Cristal's translucent white where accentSoft would vanish.
            color: Theme.surface

            Txt {
                anchors.centerIn: parent
                role: "headline"
                font.pixelSize: 24
                text: "cassette"
                color: Theme.text
            }
        }

        // Tape window with the two reels.
        Rectangle {
            id: window

            anchors.horizontalCenter: parent.horizontalCenter
            y: 72
            width: parent.width - 96
            height: 62
            radius: Math.min(Theme.radiusControl, height / 2)
            color: Theme.alpha(Theme.bg, 0.85)

            // Tape running between the reels.
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 120
                height: 14
                color: Theme.alpha(Theme.accent, 0.55)
            }

            Repeater {
                model: 2

                Item {
                    required property int index

                    x: index === 0 ? 12 : window.width - width - 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 46; height: 46

                    MorphShape {
                        visible: Theme.style.morph
                        anchors.fill: parent
                        shape: index === 0 ? "cookie6" : "cookie9"
                        color: Theme.accent
                        spin: root.running
                        spinDuration: 6000
                    }

                    Rectangle {
                        visible: !Theme.style.morph
                        anchors.fill: parent
                        radius: Theme.snap > 0 ? 6 : width / 2
                        color: "transparent"
                        border.width: 4
                        border.color: Theme.accent

                        Item {
                            id: hub

                            property real angle: 0
                            anchors.fill: parent
                            // Píxel: turn in 30° frames instead of smoothly.
                            rotation: Theme.snap > 0 ? Math.round(angle / 30) * 30 : angle

                            NumberAnimation on angle {
                                running: root.running && !Theme.style.morph && Theme.speed > 0
                                from: 0
                                to: 360
                                duration: 3200
                                loops: Animation.Infinite
                            }

                            Repeater {
                                model: 3
                                Rectangle {
                                    required property int index
                                    anchors.centerIn: parent
                                    width: 4; height: 26
                                    radius: Theme.snap > 0 ? 0 : 2
                                    color: Theme.accent
                                    rotation: index * 60
                                }
                            }
                        }
                    }
                }
            }
        }

        // Bottom guide with the two capstan holes.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: parent.width * 0.56
            height: 34
            radius: Math.min(Theme.radiusChip, 10)
            color: Theme.alpha(Theme.accentFg, 0.14)

            Row {
                anchors.centerIn: parent
                spacing: 64
                Repeater {
                    model: 2
                    Rectangle { width: 12; height: 12; radius: Theme.snap > 0 ? 0 : 6; color: Theme.alpha(Theme.accentFg, 0.45) }
                }
            }
        }
    }
}

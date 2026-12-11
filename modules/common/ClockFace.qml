import QtQuick
import qs.theme
import qs.components
import qs.services

// The big clock, drawn the way each style would draw it.
Item {
    id: root

    property real scale_: 1.0
    readonly property string kind: Theme.style.clock
    readonly property int size: Math.round(Theme.fontSize("hero") * scale_)

    implicitWidth: loader.implicitWidth
    implicitHeight: loader.implicitHeight

    Loader {
        id: loader

        sourceComponent: {
            switch (root.kind) {
            case "capsule": return capsule;
            case "blocks": return blocks;
            default: return digits;
            }
        }
    }

    // big | thin | terminal | pixel: rolling digits with an accent separator.
    Component {
        id: digits

        Row {
            spacing: root.kind === "pixel" ? 8 : 0

            Repeater {
                model: (Time.hours + ":" + Time.minutes).split("")

                Digit {
                    required property string modelData
                    value: modelData
                    pixelSize: root.size
                    weight: root.kind === "thin" ? Font.Light : Theme.displayWeight
                    letterSpacing: Theme.style.displaySpacing
                    color: modelData === ":" ? Theme.accent2 : Theme.bgFg
                }
            }
        }
    }

    // Pill: hours and minutes in the two halves of a capsule.
    Component {
        id: capsule

        Rectangle {
            implicitWidth: root.size * 3.6
            implicitHeight: root.size * 1.45
            radius: height / 2
            color: Theme.surface

            Rectangle {
                width: parent.width / 2
                height: parent.height
                radius: height / 2
                color: Theme.accent
                Rectangle { anchors.right: parent.right; width: parent.height / 2; height: parent.height; color: Theme.accent }
            }

            Row {
                anchors.fill: parent

                Item {
                    width: parent.width / 2
                    height: parent.height
                    Digit { anchors.centerIn: parent; value: Time.hours; pixelSize: root.size; color: Theme.accentFg }
                }
                Item {
                    width: parent.width / 2
                    height: parent.height
                    Digit { anchors.centerIn: parent; value: Time.minutes; pixelSize: root.size; color: Theme.text }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 2
                height: parent.height * 0.6
                color: Theme.alpha(Theme.text, 0.12)
            }
        }
    }

    // Bloque: every digit printed on its own block with a hard shadow.
    Component {
        id: blocks

        Row {
            spacing: 14

            Repeater {
                model: (Time.hours + Time.minutes).split("")

                Item {
                    required property string modelData
                    required property int index
                    width: root.size * 0.82
                    height: root.size * 1.12
                    // Breathing room between hours and minutes.
                    anchors.verticalCenter: parent ? parent.verticalCenter : undefined

                    Rectangle { x: 7; y: 7; width: parent.width; height: parent.height; radius: Theme.radiusControl; color: Theme.shadow }
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusControl
                        color: [Theme.decor0, Theme.decor0, Theme.decor2, Theme.decor1][index]
                        border.width: 3
                        border.color: Theme.outline

                        Digit {
                            anchors.centerIn: parent
                            value: modelData
                            pixelSize: root.size * 0.9
                            color: index === 3 ? "#FFFFFF" : "#111111"
                        }
                    }
                }
            }
        }
    }
}

import QtQuick
import QtQuick.Shapes
import qs.theme

// Cristal: soft pools of coloured light drifting slowly behind the glass.
// Radial gradients instead of a blur pass keep it cheap on any GPU.
Item {
    id: root

    readonly property var blobs: [
        { x: -0.1, y: -0.24, s: 0.95, c: 0, dx: 0.06, dy: 0.05, d: 21000 },
        { x: 0.62, y: 0.05, s: 0.9, c: 1, dx: -0.05, dy: 0.07, d: 26000 },
        { x: 0.28, y: 0.55, s: 1.0, c: 2, dx: 0.07, dy: -0.05, d: 24000 },
        { x: 0.68, y: -0.18, s: 0.5, c: 3, dx: -0.04, dy: 0.06, d: 18000 }
    ]

    Repeater {
        model: root.blobs

        Shape {
            id: blob

            required property var modelData
            readonly property color tint: [Theme.decor0, Theme.decor1, Theme.decor2, Theme.decor3][modelData.c]
            property real drift: 0

            width: root.height * modelData.s
            height: width
            x: root.width * (modelData.x + modelData.dx * drift)
            y: root.height * (modelData.y + modelData.dy * drift)

            SequentialAnimation on drift {
                running: Theme.speed > 0
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 1; duration: blob.modelData.d; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1; to: 0; duration: blob.modelData.d; easing.type: Easing.InOutSine }
            }

            ShapePath {
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: blob.width / 2
                    centerY: blob.height / 2
                    centerRadius: blob.width / 2
                    focalX: centerX
                    focalY: centerY
                    GradientStop { position: 0.0; color: Theme.alpha(blob.tint, 0.95) }
                    GradientStop { position: 0.55; color: Theme.alpha(blob.tint, 0.45) }
                    GradientStop { position: 1.0; color: Theme.alpha(blob.tint, 0) }
                }

                PathRectangle { width: blob.width; height: blob.height }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#30000000" : "#10FFFFFF"
    }
}

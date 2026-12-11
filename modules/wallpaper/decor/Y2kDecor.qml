import QtQuick
import QtQuick.Shapes
import qs.theme

// Y2K Cromo: sky gradient, glossy bubbles floating up and twinkling sparkles.
Item {
    id: root

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.decor0 }
            GradientStop { position: 0.7; color: Theme.decor1 }
            GradientStop { position: 1.0; color: Qt.lighter(Theme.decor1, 1.05) }
        }
    }

    Repeater {
        model: [
            { x: 0.76, s: 230, d: 26000, o: 0.0 }, { x: 0.88, s: 120, d: 19000, o: 0.4 },
            { x: 0.44, s: 160, d: 23000, o: 0.7 }, { x: 0.12, s: 90, d: 17000, o: 0.2 },
            { x: 0.62, s: 70, d: 15000, o: 0.55 }, { x: 0.3, s: 54, d: 14000, o: 0.85 }
        ]

        Shape {
            id: bubble

            required property var modelData
            property real rise: modelData.o

            width: modelData.s
            height: modelData.s
            x: root.width * modelData.x + Math.sin(rise * Math.PI * 4) * 18
            y: root.height + height - (root.height + height * 2) * rise

            NumberAnimation on rise {
                running: Theme.speed > 0
                loops: Animation.Infinite
                from: bubble.modelData.o
                to: bubble.modelData.o + 1
                duration: bubble.modelData.d
            }
            onRiseChanged: if (rise > 1) rise -= 1

            ShapePath {
                strokeColor: Theme.alpha("#FFFFFF", 0.7)
                strokeWidth: 1.5
                fillGradient: RadialGradient {
                    centerX: bubble.width * 0.5
                    centerY: bubble.height * 0.5
                    centerRadius: bubble.width * 0.5
                    focalX: bubble.width * 0.32
                    focalY: bubble.height * 0.28
                    GradientStop { position: 0.0; color: "#F2FFFFFF" }
                    GradientStop { position: 0.18; color: "#59FFFFFF" }
                    GradientStop { position: 0.7; color: Theme.alpha(Theme.decor3, 0.25) }
                    GradientStop { position: 1.0; color: Theme.alpha(Theme.accent, 0.35) }
                }
                PathAngleArc {
                    centerX: bubble.width / 2
                    centerY: bubble.height / 2
                    radiusX: bubble.width / 2 - 1
                    radiusY: bubble.height / 2 - 1
                    startAngle: 0
                    sweepAngle: 360
                }
            }
        }
    }

    Repeater {
        model: [{ x: 0.22, y: 0.14, s: 30 }, { x: 0.7, y: 0.56, s: 22 }, { x: 0.4, y: 0.33, s: 18 }, { x: 0.95, y: 0.34, s: 26 }, { x: 0.08, y: 0.5, s: 16 }]

        Shape {
            id: star

            required property var modelData
            required property int index
            x: root.width * modelData.x
            y: root.height * modelData.y
            width: modelData.s
            height: modelData.s

            SequentialAnimation on scale {
                running: Theme.speed > 0
                loops: Animation.Infinite
                PauseAnimation { duration: star.index * 700 }
                NumberAnimation { to: 0.4; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
            }

            ShapePath {
                strokeColor: "transparent"
                fillColor: "#FFFFFF"
                PathSvg {
                    path: {
                        const s = star.width, h = s / 2, k = s * 0.12;
                        return `M${h} 0 L${h + k} ${h - k} L${s} ${h} L${h + k} ${h + k} L${h} ${s} L${h - k} ${h + k} L0 ${h} L${h - k} ${h - k} Z`;
                    }
                }
            }
        }
    }
}

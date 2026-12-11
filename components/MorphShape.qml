import QtQuick
import QtQuick.Shapes
import qs.theme
import "Shapes.js" as Shapes

// A Material 3 Expressive shape that morphs (with overshoot) whenever `shape`
// changes. Used for avatars, the launcher button, decor and the lock screen.
Item {
    id: root

    property string shape: "cookie9"
    property color color: Theme.accent
    property real rotationAngle: 0       // degrees
    property bool spin: false
    property int spinDuration: 24000

    property string from: shape
    property string to: shape
    property real t: 1

    onShapeChanged: {
        from = to;
        to = shape;
        t = 0;
        morph.restart();
    }

    NumberAnimation {
        id: morph

        target: root
        property: "t"
        from: 0
        to: 1
        duration: Theme.slow
        easing.type: Easing.OutBack
        easing.overshoot: 1.4
    }

    NumberAnimation on rotationAngle {
        running: root.spin && Theme.speed > 0
        from: 0
        to: 360
        duration: root.spinDuration
        loops: Animation.Infinite
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"

            PathPolyline {
                path: Shapes.polyline(root.from, root.to, root.t, root.width, root.height, root.rotationAngle * Math.PI / 180)
            }
        }
    }
}

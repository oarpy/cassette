import QtQuick
import QtQuick.Shapes
import qs.theme

// Vector icon from Icons.qml, rendered with Qt Quick Shapes so it stays crisp at
// any size and tints with the theme.
Item {
    id: root

    property string name: "info"
    property real size: 20
    property color color: Theme.text
    property real strokeWidth: 2
    property bool filled: Icons.solid.includes(name)

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { xScale: root.size / 24; yScale: root.size / 24 }

        ShapePath {
            strokeColor: root.filled ? "transparent" : root.color
            strokeWidth: root.strokeWidth
            fillColor: root.filled ? root.color : "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg { path: Icons.path(root.name) }
        }
    }

    Behavior on color { ColorAnimation { duration: Theme.fast } }
}

import QtQuick
import QtQuick.Shapes
import qs.theme

// Determinate progress. Material 3 Expressive draws an animated wave that
// flattens when `active` is false; other styles use bar, ticks or line.
Item {
    id: root

    property real value: 0.4
    property bool active: true
    readonly property string kind: Theme.style.progress

    implicitWidth: 200
    implicitHeight: kind === "wavy" ? 12 : kind === "ticks" ? 10 : 6

    // ----- wavy ----------------------------------------------------------------
    Item {
        visible: root.kind === "wavy"
        anchors.fill: parent
        clip: true

        property real phase: 0
        property real amp: root.active ? 3 : 0
        Behavior on amp { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic } }

        NumberAnimation on phase {
            from: 0
            to: Math.PI * 2
            duration: 1100
            loops: Animation.Infinite
            running: root.visible && root.active && Theme.speed > 0
        }

        Shape {
            id: wave

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Theme.accent
                strokeWidth: 4
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap

                PathPolyline {
                    path: {
                        const pts = [];
                        const w = Math.max(4, (wave.width - 8) * root.value);
                        const amp = wave.parent.amp, ph = wave.parent.phase, mid = wave.height / 2;
                        for (let x = 0; x <= w; x += 2)
                            pts.push(Qt.point(x + 2, mid + Math.sin(x / 24 * Math.PI * 2 - ph) * amp));
                        return pts;
                    }
                }
            }
        }

        Rectangle {
            x: (wave.width - 8) * root.value + 10
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - x)
            height: 4
            radius: 2
            color: Theme.surfaceHigh
        }
    }

    // ----- bar / line --------------------------------------------------------------
    Rectangle {
        visible: root.kind === "bar" || root.kind === "line"
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.kind === "line" ? 2 : parent.height
        radius: Math.min(height / 2, Theme.radiusChip)
        color: Theme.surfaceHigh

        Rectangle {
            width: parent.width * root.value
            height: parent.height
            radius: parent.radius
            color: Theme.accent
            Behavior on width { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
        }
    }

    // ----- ticks -------------------------------------------------------------------
    Row {
        visible: root.kind === "ticks"
        anchors.fill: parent
        spacing: 2

        Repeater {
            model: 30

            Rectangle {
                required property int index
                width: (parent.width - 29 * 2) / 30
                height: parent.height
                color: (index + 0.5) / 30 <= root.value ? Theme.accent : Theme.surfaceHigh
            }
        }
    }
}

import QtQuick
import qs.theme

// Value slider (0..1). The look comes from Theme.style.slider:
//   thick    M3 Expressive / Cristal: fat track with an inset icon
//   bar      thin track with a round knob
//   ticks    discrete blocks (Terminal, Píxel)
//   line     hairline with a small knob
//   capsule  pill track filled with a two-tone cap (Pill)
Item {
    id: root

    property real value: 0.5
    property string icon: ""
    property string label: ""
    readonly property string kind: Theme.style.slider
    readonly property bool dragging: mouse.pressed
    // What is drawn: follows `value` smoothly unless the user is dragging.
    property real shown: value
    readonly property real v: Math.max(0, Math.min(1, shown))

    signal moved(real value)

    implicitWidth: 240
    implicitHeight: kind === "thick" || kind === "capsule" ? 48 : kind === "ticks" ? 26 : 32

    Accessible.role: Accessible.Slider
    Accessible.name: label

    Behavior on shown {
        enabled: !root.dragging
        NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic }
    }

    // ----- thick / capsule -------------------------------------------------------
    Rectangle {
        visible: root.kind === "thick" || root.kind === "capsule"
        anchors.fill: parent
        radius: root.kind === "capsule" ? height / 2 : Math.min(Theme.radiusControl, height / 2)
        color: Theme.surfaceHigh
        border.width: Theme.style.glass ? 1 : 0
        border.color: Theme.outline
        clip: true

        Rectangle {
            height: parent.height
            width: Math.max(parent.height, parent.width * root.v)
            radius: parent.radius
            color: Theme.accent

            Rectangle {
                visible: root.kind === "capsule"
                anchors.right: parent.right
                width: parent.height
                height: parent.height
                radius: height / 2
                color: Theme.text
            }
        }

        Icon {
            visible: root.icon !== ""
            anchors.left: parent.left
            anchors.leftMargin: (parent.height - size) / 2
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 20
            color: Theme.accentFg
        }
    }

    // ----- bar / line ------------------------------------------------------------
    Item {
        visible: root.kind === "bar" || root.kind === "line"
        anchors.fill: parent

        Rectangle {
            id: barTrack

            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: root.kind === "line" ? 2 : 10
            radius: Math.min(height / 2, Theme.radiusChip)
            color: Theme.surfaceHigh
            border.width: root.kind === "bar" ? Theme.borderWidth * 0.6 : 0
            border.color: Theme.outline

            Rectangle {
                width: parent.width * root.v
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
        }

        Rectangle {
            readonly property real d: root.kind === "line" ? 16 : 24
            width: d
            height: d
            radius: Theme.style.shadow === "hard" ? 4 : d / 2
            anchors.verticalCenter: parent.verticalCenter
            x: Theme.px(root.v * (parent.width - d))
            color: root.kind === "line" ? Theme.accent : Theme.surface
            border.width: root.kind === "line" ? 0 : Math.max(2, Theme.borderWidth)
            border.color: Theme.accent
            scale: root.dragging ? 1.25 : 1
            Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
        }
    }

    // ----- ticks -------------------------------------------------------------------
    Row {
        visible: root.kind === "ticks"
        anchors.fill: parent
        spacing: 3

        Repeater {
            model: 24

            Rectangle {
                required property int index
                readonly property bool lit: (index + 0.5) / 24 <= root.v
                width: (parent.width - 23 * 3) / 24
                height: parent.height
                color: lit ? Theme.accent : Theme.surfaceHigh
                border.width: Theme.style.key === "pixel" ? 2 : 0
                border.color: Theme.outline
                Behavior on color { ColorAnimation { duration: Theme.fast } }
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function update(x) {
            const val = Math.max(0, Math.min(1, x / width));
            root.shown = val;
            root.moved(val);
        }

        onPressed: m => update(m.x)
        onPositionChanged: m => { if (pressed) update(m.x); }
        onReleased: root.shown = Qt.binding(() => root.value)
        onWheel: w => {
            const val = Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05)));
            root.moved(val);
        }
    }
}

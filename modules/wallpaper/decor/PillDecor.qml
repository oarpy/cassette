import QtQuick
import qs.theme

// Pill: two-tone capsules floating and bobbing like spilled candy.
Item {
    id: root

    readonly property var pills: [
        { x: 0.68, y: 0.62, w: 150, r: -28, c: 0, d: 4200 },
        { x: 0.84, y: 0.77, w: 110, r: 40, c: 1, d: 5100 },
        { x: 0.45, y: 0.16, w: 86, r: 14, c: 2, d: 3900 },
        { x: 0.9, y: 0.2, w: 120, r: -50, c: 3, d: 4600 },
        { x: 0.58, y: 0.86, w: 70, r: 70, c: 1, d: 3600 },
        { x: 0.32, y: 0.74, w: 96, r: -12, c: 0, d: 4800 },
        { x: 0.76, y: 0.35, w: 60, r: 25, c: 2, d: 3300 }
    ]

    Repeater {
        model: root.pills

        Item {
            id: capsule

            required property var modelData
            readonly property color tint: [Theme.decor0, Theme.decor1, Theme.decor2, Theme.decor3][modelData.c]
            property real bob: 0

            x: root.width * modelData.x
            y: root.height * modelData.y + bob
            width: modelData.w
            height: modelData.w * 0.38
            rotation: modelData.r
            opacity: 0.9

            SequentialAnimation on bob {
                running: Theme.speed > 0
                loops: Animation.Infinite
                NumberAnimation { to: -18; duration: capsule.modelData.d; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: capsule.modelData.d; easing.type: Easing.InOutSine }
            }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Theme.dark ? Theme.surfaceHigh : "#FFFFFF"

                Rectangle {
                    x: parent.height / 2
                    width: parent.width / 2 - parent.height / 2
                    height: parent.height
                    color: capsule.tint
                }
                Rectangle {
                    width: parent.height
                    height: parent.height
                    radius: height / 2
                    color: capsule.tint
                }
            }
        }
    }
}

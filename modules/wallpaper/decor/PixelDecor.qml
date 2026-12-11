import QtQuick
import qs.theme

// Píxel: night sky with twinkling stars, a blocky sun, drifting clouds and
// stepped hills. Every moving thing snaps to a 4px grid.
Item {
    id: root

    property int tick: 0

    Timer {
        interval: 250
        repeat: true
        running: Theme.speed > 0
        onTriggered: root.tick++
    }

    Repeater {
        model: 48

        Rectangle {
            required property int index
            readonly property real rx: (index * 7919 % 1000) / 1000
            readonly property real ry: (index * 104729 % 1000) / 1000
            x: Math.round(root.width * rx / 4) * 4
            y: Math.round(root.height * 0.62 * ry / 4) * 4
            width: index % 5 === 0 ? 8 : 4
            height: width
            color: Theme.bgFg
            visible: (root.tick + index) % 9 !== 0
            opacity: 0.85
        }
    }

    // Sun: a circle approximated with stacked rows.
    Column {
        x: root.width - 260
        y: 110
        Repeater {
            model: [4, 8, 10, 12, 12, 12, 12, 10, 8, 4]
            Rectangle {
                required property int modelData
                x: (12 - modelData) * 5
                width: modelData * 10
                height: 10
                color: Theme.decor1
            }
        }
    }

    // Clouds.
    Repeater {
        model: [{ y: 0.18, w: 3, s: 60000, o: 0.1 }, { y: 0.32, w: 2, s: 80000, o: 0.6 }]

        Item {
            id: cloud

            required property var modelData
            property real p: modelData.o
            x: Math.round(((root.width + 200) * p - 200) / 4) * 4
            y: root.height * modelData.y

            NumberAnimation on p {
                running: Theme.speed > 0
                loops: Animation.Infinite
                from: cloud.modelData.o
                to: cloud.modelData.o + 1
                duration: cloud.modelData.s
            }
            onPChanged: if (p > 1) p -= 1

            Rectangle { x: 16; y: 0; width: 48 * cloud.modelData.w / 2; height: 16; color: Theme.decor0; opacity: 0.85 }
            Rectangle { x: 0; y: 16; width: 96 * cloud.modelData.w / 2; height: 16; color: Theme.decor0; opacity: 0.85 }
        }
    }

    // Hills.
    Repeater {
        model: [{ x: 0, w: 0.4, h: 170, c: 2 }, { x: 0.28, w: 0.46, h: 230, c: 3 }, { x: 0.64, w: 0.42, h: 150, c: 2 }]

        Item {
            id: hill

            required property var modelData
            x: root.width * modelData.x
            y: root.height - modelData.h
            width: root.width * modelData.w
            height: modelData.h

            Repeater {
                model: 8
                Rectangle {
                    required property int index
                    readonly property real inset: Math.abs(index - 3.5) / 3.5
                    x: Math.round(hill.width * inset * 0.42 / 8) * 8
                    y: hill.height * index / 8
                    width: hill.width - x * 2
                    height: hill.height / 8 + 1
                    color: [Theme.decor0, Theme.decor1, Theme.decor2, Theme.decor3][hill.modelData.c]
                    visible: index >= 0
                }
            }
        }
    }
}

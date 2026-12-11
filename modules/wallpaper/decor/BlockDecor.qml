import QtQuick
import qs.theme

// Bloque: dotted paper with hard-shadowed stickers that wobble on their pins.
Item {
    id: root

    Canvas {
        id: dots

        anchors.fill: parent
        property color ink: Theme.dark ? Qt.lighter(Theme.bg, 1.6) : Qt.darker(Theme.bg, 1.12)
        onInkChanged: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = ink;
            for (let y = 12; y < height; y += 24)
                for (let x = 12; x < width; x += 24) {
                    ctx.beginPath();
                    ctx.arc(x, y, 1.3, 0, Math.PI * 2);
                    ctx.fill();
                }
        }
    }

    Repeater {
        model: [
            { x: 0.72, y: 0.58, w: 220, h: 220, r: 110, c: 0, rot: -8 },
            { x: 0.86, y: 0.2, w: 150, h: 150, r: 0, c: 1, rot: 12 },
            { x: 0.56, y: 0.78, w: 260, h: 90, r: 45, c: 2, rot: 4 },
            { x: 0.4, y: 0.12, w: 120, h: 120, r: 0, c: 3, rot: 30 }
        ]

        Item {
            id: sticker

            required property var modelData
            property real wobble: 0

            x: root.width * modelData.x
            y: root.height * modelData.y
            width: modelData.w
            height: modelData.h
            rotation: modelData.rot + wobble

            SequentialAnimation on wobble {
                running: Theme.speed > 0
                loops: Animation.Infinite
                NumberAnimation { to: 3; duration: 2600 + sticker.modelData.w * 4; easing.type: Easing.InOutQuad }
                NumberAnimation { to: -3; duration: 2600 + sticker.modelData.w * 4; easing.type: Easing.InOutQuad }
            }

            Rectangle {
                x: 8
                y: 8
                width: parent.width
                height: parent.height
                radius: sticker.modelData.r
                color: Theme.shadow
            }
            Rectangle {
                anchors.fill: parent
                radius: sticker.modelData.r
                color: [Theme.decor0, Theme.decor1, Theme.decor2, Theme.decor3][sticker.modelData.c]
                border.width: 3
                border.color: Theme.outline
            }
        }
    }
}

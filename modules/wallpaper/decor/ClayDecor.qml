import QtQuick
import QtQuick.Effects
import qs.theme

// Arcilla: extruded discs and a sunken well breathing very slowly.
Item {
    id: root

    Repeater {
        model: [
            { x: 0.76, y: 0.52, s: 300, inset: false, d: 9000 },
            { x: 0.66, y: 0.12, s: 140, inset: false, d: 7000 },
            { x: 0.9, y: 0.08, s: 80, inset: false, d: 6000 },
            { x: 0.79, y: 0.56, s: 220, inset: true, d: 9000 },
            { x: 0.46, y: 0.7, s: 120, inset: false, d: 8000 }
        ]

        Item {
            id: disc

            required property var modelData
            property real breathe: 0

            x: root.width * modelData.x
            y: root.height * modelData.y + breathe * 10
            width: modelData.s
            height: modelData.s

            SequentialAnimation on breathe {
                running: Theme.speed > 0 && !disc.modelData.inset
                loops: Animation.Infinite
                NumberAnimation { to: 1; duration: disc.modelData.d; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: disc.modelData.d; easing.type: Easing.InOutSine }
            }

            Rectangle {
                id: face

                anchors.fill: parent
                radius: width / 2
                color: Theme.bg
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                source: face
                anchors.fill: face
                shadowEnabled: true
                shadowBlur: 1
                shadowColor: Theme.shadow
                shadowHorizontalOffset: disc.modelData.inset ? -10 : 16
                shadowVerticalOffset: disc.modelData.inset ? -10 : 16
                autoPaddingEnabled: true
            }
            MultiEffect {
                source: face
                anchors.fill: face
                shadowEnabled: true
                shadowBlur: 1
                shadowColor: Theme.shadowLight
                shadowHorizontalOffset: disc.modelData.inset ? 10 : -16
                shadowVerticalOffset: disc.modelData.inset ? 10 : -16
                autoPaddingEnabled: true
            }

            Rectangle {
                visible: !disc.modelData.inset && disc.modelData.s < 150
                anchors.centerIn: parent
                width: parent.width * 0.3
                height: width
                radius: width / 2
                color: Theme.accent
                opacity: 0.85
            }
        }
    }
}

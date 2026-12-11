import QtQuick
import qs.theme
import qs.components

// Material 3 Expressive: giant library shapes that slowly spin and morph into
// one another every few seconds.
Item {
    id: root

    property int step: 0
    readonly property var sets: [
        ["cookie9", "clover4", "burst", "sunny"],
        ["clover8", "cookie12", "pentagon", "cookie6"],
        ["sunny", "cookie4", "flower", "clover4"]
    ]
    readonly property var set: sets[step % sets.length]

    Timer {
        interval: 7000
        repeat: true
        running: Theme.speed > 0
        onTriggered: root.step++
    }

    MorphShape {
        x: root.width - width * 0.72
        y: root.height * 0.12
        width: root.height * 0.86
        height: width
        shape: root.set[0]
        color: Theme.decor0
        spin: true
        spinDuration: 90000
    }

    MorphShape {
        x: root.width * 0.52
        y: -height * 0.3
        width: root.height * 0.46
        height: width
        shape: root.set[1]
        color: Theme.decor1
        rotationAngle: 18
    }

    MorphShape {
        x: root.width * 0.3
        y: root.height - height * 0.62
        width: root.height * 0.54
        height: width
        shape: root.set[2]
        color: Theme.decor2
        spin: true
        spinDuration: 120000
    }

    MorphShape {
        x: root.width - width - root.width * 0.09
        y: root.height * 0.63
        width: root.height * 0.15
        height: width
        shape: root.set[3]
        color: Theme.decor3
        spin: true
        spinDuration: 30000
    }
}

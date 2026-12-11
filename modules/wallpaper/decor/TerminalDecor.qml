import QtQuick
import QtQuick.Shapes
import qs.theme
import qs.services

// Terminal: a live boot log typing itself, CRT scanlines, vignette and flicker.
Item {
    id: root

    readonly property var script: [
        "[  OK  ] Montado /home",
        "[  OK  ] Iniciado PipeWire Multimedia Service",
        "[  OK  ] Alcanzado el objetivo Graphical Interface",
        "cassette: estilo=terminal paleta=" + Theme.palette.name.toLowerCase(),
        "dms@shell:~$ uptime",
        " " + Time.hours + ":" + Time.minutes + "  up 3 días, 2 usuarios, carga 0,42",
        "dms@shell:~$ "
    ]
    property int lines: 0

    Timer {
        interval: 420
        repeat: true
        running: root.lines < root.script.length && Theme.speed > 0
        onTriggered: root.lines++
        Component.onCompleted: if (Theme.speed === 0) root.lines = root.script.length
    }

    Column {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 96
        anchors.bottomMargin: 150
        width: 620
        spacing: 2

        Repeater {
            model: root.script.slice(0, root.lines)

            Text {
                required property string modelData
                required property int index
                text: modelData + (index === root.lines - 1 && cursor.on ? "▌" : "")
                font.family: Theme.fontDisplay
                font.pixelSize: 24
                color: modelData.startsWith("[  OK") ? Theme.textMuted : Theme.text
                opacity: 0.85
            }
        }
    }

    Timer {
        id: cursor

        property bool on: true
        interval: 530
        repeat: true
        running: true
        onTriggered: on = !on
    }

    // Vignette.
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: root.width / 2
                centerY: root.height / 2
                centerRadius: root.width * 0.75
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.55; color: "transparent" }
                GradientStop { position: 1.0; color: "#D0000000" }
            }
            PathRectangle { width: root.width; height: root.height }
        }
    }

    // Scanlines.
    Canvas {
        anchors.fill: parent
        opacity: 0.5
        onWidthChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "rgba(0,0,0,0.5)";
            for (let y = 0; y < height; y += 3)
                ctx.fillRect(0, y, width, 1);
        }
    }

    // Phosphor flicker.
    Rectangle {
        anchors.fill: parent
        color: Theme.accent
        opacity: 0

        SequentialAnimation on opacity {
            running: Theme.speed > 0
            loops: Animation.Infinite
            NumberAnimation { to: 0.025; duration: 90 }
            NumberAnimation { to: 0; duration: 140 }
            PauseAnimation { duration: 4200 }
        }
    }
}

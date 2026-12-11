import QtQuick
import QtQuick.Effects
import qs.theme

// Style-aware container. The single place that knows how a style draws a
// "thing with a background": tonal fill, hard offset shadow, neumorphic relief,
// phosphor glow, chrome gloss or frosted glass.
//
// level: panel | high | low | accent | soft | outline | ghost | bg
Item {
    id: root

    property string level: "panel"
    property real radius: level === "panel" ? Theme.radius : Theme.radiusControl
    property color color: {
        switch (level) {
        case "high": return Theme.surfaceHigh;
        case "low": return Theme.surfaceLow;
        case "accent": return Theme.accent;
        case "soft": return Theme.accentSoft;
        case "bg": return Theme.bg;
        case "outline": return "transparent";
        case "ghost": return root.hovered ? Theme.surfaceLow : "transparent";
        default: return Theme.surface;
        }
    }
    property color borderColor: Theme.outline
    property real borderWidth: level === "ghost" ? 0 : level === "outline" ? Math.max(1, Theme.borderWidth) : Theme.borderWidth
    property bool elevated: level === "panel"
    property bool pressed: false
    property bool hovered: false
    property bool inset: false   // neumorphic "sunken" well (inputs, tracks)

    default property alias content: inner.data
    readonly property real r: Math.min(radius, height / 2, width / 2)
    readonly property string kind: {
        const s = Theme.style.shadow;
        if (level === "ghost" || level === "outline")
            return "none";
        if (s === "hard")
            return elevated || level === "accent" || level === "high" ? "hard" : "none";
        if (s === "neumorph")
            return "neumorph";
        return elevated ? s : "none";
    }
    readonly property real pressDepth: pressed ? 1 : 0

    // ----- hard offset shadow (Bloque, Píxel) ---------------------------------
    Rectangle {
        visible: root.kind === "hard"
        x: Theme.shadowOffset
        y: Theme.shadowOffset
        width: root.width
        height: root.height
        radius: root.r
        color: Theme.shadow
    }

    // ----- soft drop shadow / glow -----------------------------------------------
    MultiEffect {
        visible: root.kind === "soft" || root.kind === "glow"
        source: shadowSource
        anchors.fill: shadowSource
        shadowEnabled: true
        shadowBlur: root.kind === "glow" ? 0.6 : 1.0
        shadowColor: root.kind === "glow" ? Theme.alpha(Theme.accent, 0.35) : Theme.alpha(Theme.shadow, Theme.dark ? 0.55 : 0.18)
        shadowVerticalOffset: root.kind === "glow" ? 0 : Theme.shadowOffset * (1 - root.pressDepth * 0.6)
        shadowHorizontalOffset: 0
        autoPaddingEnabled: true
    }

    // ----- neumorphic relief (Arcilla) ------------------------------------------
    MultiEffect {
        visible: root.kind === "neumorph"
        source: shadowSource
        anchors.fill: shadowSource
        shadowEnabled: true
        shadowBlur: 0.9
        shadowColor: Theme.shadow
        shadowOpacity: root.inset ? 0 : 1 - root.pressDepth
        shadowHorizontalOffset: Theme.shadowOffset * 0.8
        shadowVerticalOffset: Theme.shadowOffset * 0.8
        autoPaddingEnabled: true
        Behavior on shadowOpacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
    }
    MultiEffect {
        visible: root.kind === "neumorph"
        source: shadowSource
        anchors.fill: shadowSource
        shadowEnabled: true
        shadowBlur: 0.9
        shadowColor: Theme.shadowLight
        shadowOpacity: root.inset ? 0 : 1 - root.pressDepth
        shadowHorizontalOffset: -Theme.shadowOffset * 0.8
        shadowVerticalOffset: -Theme.shadowOffset * 0.8
        autoPaddingEnabled: true
        Behavior on shadowOpacity { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        id: shadowSource

        anchors.fill: parent
        radius: root.r
        color: Theme.alpha(Theme.shadow, 1)
        visible: false
        layer.enabled: root.kind === "soft" || root.kind === "glow" || root.kind === "neumorph"
    }

    // ----- body -------------------------------------------------------------------
    Rectangle {
        id: body

        width: root.width
        height: root.height
        x: root.kind === "hard" ? Theme.shadowOffset * root.pressDepth : 0
        y: root.kind === "hard" ? Theme.shadowOffset * root.pressDepth : 0
        radius: root.r
        color: root.inset || (root.kind === "neumorph" && root.pressed) ? Qt.darker(root.color, Theme.dark ? 0.92 : 1.04) : root.color
        border.color: root.borderColor
        border.width: root.borderWidth
        gradient: Theme.style.gloss && root.level !== "ghost" && root.level !== "outline" ? gloss : null

        Gradient {
            id: gloss

            GradientStop { position: 0.0; color: Qt.lighter(root.color, 1.12) }
            GradientStop { position: 0.48; color: root.color }
            GradientStop { position: 0.52; color: Qt.darker(root.color, 1.04) }
            GradientStop { position: 1.0; color: Qt.darker(root.color, 1.1) }
        }

        Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
        Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot } }

        // Glass: inner top highlight that sells the frosted edge.
        Rectangle {
            visible: Theme.style.glass && root.level !== "ghost"
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(0, root.r - 1)
            color: "transparent"
            border.width: 1
            border.color: Theme.alpha("#FFFFFF", Theme.dark ? 0.08 : 0.35)
        }

        // Y2K: specular highlight across the top half.
        Rectangle {
            visible: Theme.style.gloss && root.level !== "ghost" && root.level !== "outline"
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 2 }
            height: parent.height * 0.45
            radius: Math.max(0, root.r - 2)
            gradient: Gradient {
                GradientStop { position: 0.0; color: Theme.alpha("#FFFFFF", 0.65) }
                GradientStop { position: 1.0; color: Theme.alpha("#FFFFFF", 0.05) }
            }
        }

        // Terminal: scanlines baked into every surface.
        Canvas {
            visible: Theme.style.scanlines && root.level === "panel"
            anchors.fill: parent
            opacity: 0.35
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.fillStyle = "rgba(0,0,0,0.55)";
                for (let y = 0; y < height; y += 3)
                    ctx.fillRect(0, y, width, 1);
            }
        }

        Item {
            id: inner

            anchors.fill: parent
        }
    }
}

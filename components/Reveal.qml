import QtQuick
import QtQuick.Effects
import qs.theme

// Enter/exit choreography for panels. Wrap a panel's content in a Reveal and
// drive `shown`; the style's `enter` decides how it arrives:
//   slide  translate from the anchored edge + fade
//   pop    scale from 0.88 with overshoot (M3 Expressive, Pill)
//   fade   cushioned fade + subtle scale (Arcilla)
//   drop   falls in snapped to the pixel grid (Píxel)
//   type   reveals top→bottom like a terminal drawing lines
//   blur   frosted blur that clears while it fades in (Cristal)
//   shine  scale + a specular sweep across (Y2K)
//   press  short bounce from below (Bloque)
// Keep the hosting window mapped while `active` is true.
Item {
    id: root

    property bool shown: false
    property string edge: "top"        // top | bottom | left | right | center
    property string mode: Theme.enter
    property real progress: shown ? 1 : 0
    readonly property bool active: shown || progress > 0.001
    default property alias content: holder.data

    Behavior on progress {
        NumberAnimation {
            duration: root.shown ? Theme.slow : Theme.normal
            easing.type: root.shown ? (root.mode === "pop" || root.mode === "press" ? Easing.OutBack : root.mode === "type" || root.mode === "drop" ? Easing.Linear : Easing.OutCubic) : Easing.InCubic
            easing.overshoot: Theme.overshoot
        }
    }

    readonly property real p: mode === "drop" ? Math.round(progress * 6) / 6 : progress
    readonly property real travel: mode === "slide" ? 36 : mode === "drop" ? 64 : mode === "press" ? 22 : 0
    readonly property real dir: edge === "bottom" || edge === "right" ? 1 : -1

    Item {
        id: holder

        anchors.fill: parent
        opacity: root.mode === "type" ? (root.progress > 0 ? 1 : 0) : Math.min(1, root.p * 1.4)
        scale: root.mode === "pop" ? 0.88 + 0.12 * root.progress : root.mode === "fade" || root.mode === "shine" || root.mode === "blur" ? 0.97 + 0.03 * root.progress : 1
        transform: Translate {
            x: root.edge === "left" || root.edge === "right" ? Theme.px(root.dir * root.travel * (1 - root.p)) : 0
            y: root.edge === "top" || root.edge === "bottom" || root.edge === "center" ? Theme.px((root.edge === "center" ? 1 : root.dir) * root.travel * (1 - root.p)) : 0
        }

        layer.enabled: (root.mode === "blur" || root.mode === "type") && root.progress < 0.999
        layer.effect: MultiEffect {
            blurEnabled: root.mode === "blur"
            blurMax: 48
            blur: 1 - root.progress
            maskEnabled: root.mode === "type"
            maskSource: typeMask
            maskThresholdMin: 0.5
        }
    }

    // Terminal: a hard mask that grows line by line.
    Item {
        id: typeMask

        anchors.fill: parent
        visible: false
        layer.enabled: root.mode === "type"

        Rectangle {
            width: parent.width
            height: Math.round(parent.height * root.progress / 18) * 18
            color: "white"
        }
    }

    // Y2K: specular sweep while opening.
    Rectangle {
        visible: root.mode === "shine" && root.shown && root.progress < 0.99
        width: parent.width * 0.35
        height: parent.height * 1.6
        y: -parent.height * 0.3
        x: -width + (parent.width + width * 2) * root.progress
        rotation: 18
        opacity: 0.55
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: "#FFFFFFFF" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}

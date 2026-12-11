import QtQuick
import qs.theme

// On/off switch. The look comes from Theme.style.toggle:
//   expressive  thumb grows and shows a check, M3 Expressive
//   pill        classic rounded switch
//   capsule     two-tone capsule knob (Pill)
//   square      squared track and knob (Bloque, Píxel)
//   text        "[x] sí" / "[ ] no" (Terminal)
//   check       checkbox
Item {
    id: root

    property bool checked: false
    property string label: ""
    readonly property string kind: Theme.style.toggle

    signal toggled(bool value)

    implicitWidth: kind === "text" ? textual.implicitWidth : kind === "check" ? 28 : kind === "capsule" ? 76 : kind === "square" ? 58 : 52
    implicitHeight: kind === "text" ? 24 : kind === "check" ? 28 : kind === "capsule" ? 40 : 32

    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: checked

    // ----- track -------------------------------------------------------------
    Rectangle {
        id: track

        visible: root.kind !== "text"
        anchors.fill: parent
        radius: root.kind === "square" || root.kind === "check" ? Math.min(Theme.radiusControl, 6) : height / 2
        color: {
            if (root.kind === "capsule")
                return Theme.surfaceHigh;
            if (root.kind === "check")
                return root.checked ? Theme.accent : "transparent";
            return root.checked ? Theme.accent : Theme.surfaceHigh;
        }
        border.width: root.kind === "expressive" ? (root.checked ? 0 : 2) : root.kind === "pill" ? 0 : Math.max(2, Theme.borderWidth)
        border.color: root.kind === "expressive" ? Theme.textMuted : Theme.outline
        Behavior on color { ColorAnimation { duration: Theme.normal } }
    }

    // ----- thumb -------------------------------------------------------------
    Rectangle {
        id: thumb

        visible: root.kind !== "text" && root.kind !== "check"
        readonly property real d: {
            switch (root.kind) {
            case "expressive": return root.checked || mouse.pressed ? 24 : 16;
            case "capsule": return 32;
            case "square": return 22;
            default: return 24;
            }
        }
        width: root.kind === "capsule" ? 40 : d
        height: d
        radius: root.kind === "square" ? Math.min(Theme.radiusControl * 0.4, 4) : height / 2
        anchors.verticalCenter: parent.verticalCenter
        x: Theme.px(root.checked ? root.width - width - (root.height - height) / 2 : (root.height - height) / 2)
        color: root.kind === "capsule" ? "transparent" : root.checked ? Theme.accentFg : root.kind === "expressive" ? Theme.textMuted : Theme.text

        Behavior on x { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot * 1.4 } }
        Behavior on width { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
        Behavior on height { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }
        Behavior on color { ColorAnimation { duration: Theme.normal } }

        // Pill: two-tone capsule knob.
        Row {
            visible: root.kind === "capsule"
            anchors.fill: parent
            Rectangle { width: parent.width / 2; height: parent.height; radius: height / 2; color: root.checked ? Theme.accent : Theme.textMuted; Behavior on color { ColorAnimation { duration: Theme.normal } } }
            Rectangle { width: parent.width / 2; height: parent.height; radius: height / 2; color: root.checked ? Theme.text : Theme.outline; Behavior on color { ColorAnimation { duration: Theme.normal } } }
        }

        Icon {
            visible: root.kind === "expressive"
            anchors.centerIn: parent
            name: "check"
            size: 14
            strokeWidth: 3
            color: Theme.accent
            opacity: root.checked ? 1 : 0
            scale: root.checked ? 1 : 0.4
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
        }
    }

    // ----- checkbox tick ---------------------------------------------------------
    Icon {
        visible: root.kind === "check"
        anchors.centerIn: parent
        name: "check"
        size: 18
        strokeWidth: 3
        color: Theme.accentFg
        scale: root.checked ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Theme.normal; easing.type: Easing.OutBack } }
    }

    // ----- terminal text ---------------------------------------------------------
    Txt {
        id: textual

        visible: root.kind === "text"
        anchors.verticalCenter: parent.verticalCenter
        role: "mono"
        font.pixelSize: Theme.fontSize("body")
        text: root.checked ? "[x] sí" : "[ ] no"
        color: root.checked ? Theme.accent : Theme.textMuted
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        anchors.margins: -6
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}

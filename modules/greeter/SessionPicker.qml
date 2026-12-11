import QtQuick
import qs.theme
import qs.components
import qs.services

// "‹ Hyprland ›": which Wayland session starts after login. The name slides
// in from the side it was cycled towards.
Item {
    id: root

    readonly property string label: Greeter.session ? Greeter.session.name : "Sin sesiones"
    readonly property bool many: Greeter.sessions.length > 1
    property int direction: 1

    implicitHeight: 40

    onLabelChanged: swap.restart()

    function cycle(step) {
        direction = step;
        Greeter.cycleSession(step);
    }

    IconBtn {
        visible: root.many
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        icon: "chevronLeft"
        variant: "ghost"
        size: 34
        iconSize: 16
        tooltip: "Sesión anterior"
        onClicked: root.cycle(-1)
    }

    Row {
        id: name

        anchors.centerIn: parent
        spacing: 8

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "monitor"
            size: 16
            color: Theme.accentText
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            role: "title"
            font.pixelSize: Theme.fontSize("body")
            text: root.label
        }

        property real shift: 0
        transform: Translate { x: Theme.px(name.shift) }
    }

    SequentialAnimation {
        id: swap

        PropertyAction { target: name; property: "opacity"; value: 0 }
        PropertyAction { target: name; property: "shift"; value: 18 * root.direction }
        ParallelAnimation {
            NumberAnimation { target: name; property: "opacity"; to: 1; duration: Theme.normal }
            NumberAnimation { target: name; property: "shift"; to: 0; duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot }
        }
    }

    IconBtn {
        visible: root.many
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        icon: "chevronRight"
        variant: "ghost"
        size: 34
        iconSize: 16
        tooltip: "Sesión siguiente"
        onClicked: root.cycle(1)
    }
}

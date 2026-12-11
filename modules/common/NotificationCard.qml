import QtQuick
import qs.theme
import qs.components
import qs.services

// One notification. Swipe it sideways (or press ×) to dismiss; actions invoke
// the sender. Shared by popups and the control center history.
Item {
    id: root

    property var entry: ({})
    property bool popup: false
    property real timeout: 0         // ms, popups only
    property bool showActions: true

    signal dismissed()

    implicitWidth: 380
    implicitHeight: card.implicitHeight

    // ----- swipe to dismiss -------------------------------------------------------
    property real dragX: 0
    readonly property real threshold: width * 0.35

    function dismiss(direction) {
        fling.to = (direction || 1) * (width + 40);
        fling.start();
    }

    NumberAnimation {
        id: fling
        target: root
        property: "dragX"
        duration: Theme.normal
        easing.type: Easing.InCubic
        onFinished: root.dismissed()
    }

    NumberAnimation {
        id: snapBack
        target: root
        property: "dragX"
        to: 0
        duration: Theme.normal
        easing.type: Easing.OutBack
    }

    Surface {
        id: card

        x: root.dragX
        width: root.width
        opacity: 1 - Math.min(0.8, Math.abs(root.dragX) / root.width)
        implicitHeight: content.implicitHeight + 32
        level: root.popup ? "panel" : "high"
        elevated: root.popup
        radius: Math.min(Theme.radius, 28)

        Column {
            id: content

            x: 16; y: 16
            width: parent.width - 32
            spacing: 8

            Row {
                width: parent.width
                spacing: 12

                Surface {
                    width: 40
                    height: 40
                    level: root.entry.urgency === "critical" ? "accent" : "soft"
                    elevated: false
                    radius: Theme.style.morph ? 14 : Math.min(Theme.radiusControl, 20)

                    Icon {
                        anchors.centerIn: parent
                        name: root.entry.icon || "bell"
                        size: 20
                        color: root.entry.urgency === "critical" ? Theme.accentFg : Theme.accentSoftFg
                    }
                }

                Column {
                    width: parent.width - 52 - closeBtn.width
                    spacing: 2

                    Row {
                        width: parent.width
                        Txt {
                            width: parent.width - when.implicitWidth
                            role: "caption"
                            color: Theme.textMuted
                            text: root.entry.app ?? ""
                        }
                        Txt {
                            id: when
                            role: "caption"
                            color: Theme.textMuted
                            text: root.entry.time ? Notifs.relative(root.entry.time) : ""
                        }
                    }
                    Txt {
                        width: parent.width
                        role: "title"
                        text: root.entry.summary ?? ""
                    }
                    Txt {
                        width: parent.width
                        visible: text !== ""
                        role: "body"
                        color: Theme.textMuted
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        text: root.entry.body ?? ""
                    }
                }

                IconBtn {
                    id: closeBtn
                    icon: "close"
                    variant: "ghost"
                    size: 30
                    iconSize: 14
                    tooltip: "Descartar"
                    onClicked: root.dismiss(1)
                }
            }

            Row {
                visible: root.showActions && (root.entry.actions ?? []).length > 0
                x: 52
                spacing: 8

                Repeater {
                    model: root.entry.actions ?? []
                    Btn {
                        required property var modelData
                        required property int index
                        text: modelData.label
                        variant: index === 0 ? "filled" : "tonal"
                        height: 36
                        onClicked: Notifs.invoke(root.entry.uid, modelData.id)
                    }
                }
            }

            // Popup lifetime.
            Rectangle {
                visible: root.popup && root.timeout > 0
                width: parent.width
                height: 3
                radius: 1.5
                color: Theme.surfaceHigh

                Rectangle {
                    id: life
                    height: parent.height
                    radius: parent.radius
                    color: Theme.accent
                    width: parent.width
                    NumberAnimation on width {
                        running: root.popup && root.timeout > 0 && !hover.hovered
                        to: 0
                        duration: root.timeout
                        onFinished: root.dismiss(1)
                    }
                }
            }
        }
    }

    HoverHandler { id: hover }

    DragHandler {
        target: null
        xAxis.enabled: true
        yAxis.enabled: false
        onActiveChanged: {
            if (active)
                return;
            if (Math.abs(root.dragX) > root.threshold)
                root.dismiss(root.dragX > 0 ? 1 : -1);
            else
                snapBack.start();
        }
        onTranslationChanged: if (active) root.dragX = translation.x
    }
}

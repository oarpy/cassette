import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.modules.settings

// Style gallery. Each card previews the style with its own first palette and
// display font, independent of the active theme.
Column {
    id: root

    spacing: 20

    PageHeader {
        width: parent.width
        title: "Estilo"
        sub: "Cada estilo cambia formas, tipografía, disposición y movimiento. Los colores se reparten en paletas."
    }

    Grid {
        id: grid

        width: parent.width
        columns: 2
        spacing: 16

        Repeater {
            model: Theme.styles

            Item {
                id: card

                required property var modelData
                required property int index
                readonly property var pal: modelData.palettes[0]
                readonly property bool current: modelData.key === Theme.style.key

                width: (grid.width - grid.spacing) / 2
                height: 170
                scale: mouse.pressed ? 0.97 : mouse.containsMouse ? 1.015 : 1
                Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }

                Rectangle {
                    anchors.fill: parent
                    radius: Math.min(card.modelData.radius, 28)
                    color: card.pal.bg
                    border.width: card.current ? 3 : Math.max(1, card.modelData.borderWidth)
                    border.color: card.current ? Theme.accent : card.pal.outline
                    clip: true

                    // Mini surface in the style's own geometry.
                    Rectangle {
                        x: 18; y: 18
                        width: parent.width * 0.5
                        height: 70
                        radius: Math.min(card.modelData.radius, 35)
                        color: card.pal.surface
                        border.width: card.modelData.borderWidth
                        border.color: card.pal.outline

                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Rectangle { width: 40; height: 24; radius: Math.min(card.modelData.radiusControl, 12); color: card.pal.accent }
                            Rectangle { width: 24; height: 24; radius: Math.min(card.modelData.radiusChip, 12); color: card.pal.accent2 }
                            Rectangle { width: 24; height: 24; radius: Math.min(card.modelData.radiusChip, 12); color: card.pal.accentSoft }
                        }
                    }

                    Text {
                        x: parent.width * 0.58
                        y: 18
                        text: "14:32"
                        font.family: card.modelData.fontDisplay
                        font.pixelSize: Math.round(48 * Math.min(1, card.modelData.displayScale * 1.12))
                        font.weight: card.modelData.displayWeight
                        color: card.pal.onBg
                    }

                    Column {
                        x: 18
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 16
                        width: parent.width - 36
                        spacing: 2
                        Text { text: card.modelData.name; font.family: card.modelData.fontDisplay; font.pixelSize: Math.round(22 * Math.min(1, card.modelData.displayScale + 0.3)); font.weight: card.modelData.displayWeight; color: card.pal.onBg }
                        Text { width: parent.width; text: card.modelData.tagline; elide: Text.ElideRight; font.family: card.modelData.fontBody; font.pixelSize: 13; color: card.pal.onBgMuted }
                    }

                    Rectangle {
                        visible: card.current
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        width: 30; height: 30; radius: 15
                        color: Theme.accent
                        Icon { anchors.centerIn: parent; name: "check"; size: 16; strokeWidth: 3; color: Theme.accentFg }
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Config.style = card.modelData.key
                }
            }
        }
    }
}

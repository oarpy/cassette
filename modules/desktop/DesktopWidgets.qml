import QtQuick
import qs.config
import qs.theme
import qs.components
import qs.services
import qs.modules.common

// Clock, date chips and now-playing drawn on the wallpaper.
// Placement follows the style (left column or centred hero) and keeps clear of
// the bar and dock.
Item {
    id: root

    readonly property real topInset: (Theme.barPosition === "top" ? Theme.barSize : 0) + 48
    readonly property real bottomInset: (Theme.barPosition === "bottom" ? Theme.barSize : 0) + (Theme.dockVisible ? 110 : 0) + 40
    readonly property real leftInset: (Theme.barVertical ? Theme.barSize : 0) + 64
    readonly property bool centered: Theme.style.clockAlign === "center"

    // Entrance: the hero rises into place whenever the style changes.
    property real rise: 1
    Connections {
        target: Theme
        function onStyleChanged() {
            root.rise = 0;
            riseAnim.restart();
        }
    }
    NumberAnimation {
        id: riseAnim

        target: root
        property: "rise"
        to: 1
        duration: Theme.slow * 1.4
        easing.type: Theme.easing === Easing.Linear ? Easing.OutCubic : Theme.easing
        easing.overshoot: Theme.overshoot
    }

    Column {
        id: hero

        x: root.centered ? (root.width - width) / 2 + (Theme.barVertical ? Theme.barSize / 2 : 0) : root.leftInset
        y: root.topInset + Theme.px(40 * (1 - root.rise))
        opacity: Math.min(1, root.rise * 1.5)
        spacing: 14

        ClockFace {
            x: root.centered ? (parent.width - width) / 2 : 0
        }

        TypeText {
            x: root.centered ? (parent.width - width) / 2 : 0
            role: "headline"
            font.pixelSize: Math.round(Theme.fontSize("headline") * (Theme.style.displayScale < 0.8 ? 1.2 : 0.85))
            font.weight: Font.Normal
            color: Theme.bgFg
            fullText: Time.dateLong
            cursor: false
        }

        Row {
            x: root.centered ? (parent.width - width) / 2 : 0
            spacing: 8

            Surface {
                level: "high"
                elevated: false
                width: weatherRow.implicitWidth + 28
                height: 38
                radius: Math.min(Theme.radiusChip, 19)
                Row {
                    id: weatherRow
                    anchors.centerIn: parent
                    spacing: 8
                    Icon { name: Weather.icon; size: 18; anchors.verticalCenter: parent.verticalCenter }
                    Txt { text: Weather.temperature + "° " + Weather.condition; role: "label"; anchors.verticalCenter: parent.verticalCenter }
                }
            }
            Surface {
                level: "soft"
                elevated: false
                width: eventRow.implicitWidth + 28
                height: 38
                radius: Math.min(Theme.radiusChip, 19)
                Row {
                    id: eventRow
                    anchors.centerIn: parent
                    spacing: 8
                    Icon { name: "calendar"; size: 18; color: Theme.accentSoftFg; anchors.verticalCenter: parent.verticalCenter }
                    Txt { text: "Revisión de diseño · 16:00"; role: "label"; color: Theme.accentSoftFg; anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
    }

    MediaCard {
        visible: Media.available
        width: 420
        x: root.centered ? (root.width - width) / 2 : root.leftInset
        y: root.centered ? hero.y + hero.height + 40 : root.height - root.bottomInset - height
        opacity: Math.min(1, root.rise * 1.2)
        transform: Translate { y: Theme.px(30 * (1 - root.rise)) }
    }
}

import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Settings window. The sidebar indicator glides between sections and pages
// slide/fade in with the active style's motion.
Scope {
    FloatingWindow {
        id: win

        visible: Panels.settings
        title: "cassette · Ajustes"
        implicitWidth: 1120
        implicitHeight: 760
        color: Theme.bg
        onVisibleChanged: if (!visible) Panels.settings = false

        readonly property var pages: [
            { id: "style", label: "Estilo", icon: "layers" },
            { id: "palette", label: "Paleta y fondo", icon: "palette" },
            { id: "layout", label: "Barra y dock", icon: "bar" },
            { id: "motion", label: "Animaciones", icon: "motion" },
            { id: "notifications", label: "Notificaciones", icon: "bell" },
            { id: "lock", label: "Bloqueo", icon: "lock" },
            { id: "about", label: "Acerca de", icon: "info" }
        ]
        readonly property int index: Math.max(0, pages.findIndex(p => p.id === Panels.settingsPage))

        Rectangle {
            anchors.fill: parent
            color: Theme.bg
        }

        // ----- sidebar -----------------------------------------------------------------
        Surface {
            id: side

            x: 16; y: 16
            width: 260
            height: parent.height - 32

            Column {
                x: 16; y: 20
                width: parent.width - 32
                spacing: 18

                Row {
                    spacing: 12
                    MorphShape {
                        visible: Theme.style.morph
                        width: 40; height: 40
                        shape: ["cookie9", "clover4", "sunny", "pentagon", "burst", "cookie12", "flower"][win.index]
                        color: Theme.accent
                    }
                    Surface {
                        visible: !Theme.style.morph
                        width: 40; height: 40
                        level: "accent"
                        elevated: false
                        Icon { anchors.centerIn: parent; name: "settings"; color: Theme.accentFg }
                    }
                    Txt { role: "headline"; text: "Ajustes"; anchors.verticalCenter: parent.verticalCenter }
                }

                Item {
                    width: parent.width
                    height: win.pages.length * 48

                    // Sliding selection.
                    Surface {
                        width: parent.width
                        height: 44
                        y: Theme.px(win.index * 48)
                        level: "accent"
                        elevated: false
                        radius: Math.min(Theme.radiusControl, 22)
                        Behavior on y { NumberAnimation { duration: Theme.normal; easing.type: Theme.easing; easing.overshoot: Theme.overshoot } }
                    }

                    Column {
                        width: parent.width
                        spacing: 4

                        Repeater {
                            model: win.pages

                            Item {
                                id: nav

                                required property var modelData
                                required property int index
                                readonly property bool current: index === win.index

                                width: parent.width
                                height: 44

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: 14
                                    spacing: 12
                                    Icon { name: nav.modelData.icon; size: 18; color: nav.current ? Theme.accentFg : Theme.text }
                                    Txt { role: "title"; font.pixelSize: Theme.fontSize("body"); text: nav.modelData.label; color: nav.current ? Theme.accentFg : Theme.text }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Panels.settingsPage = nav.modelData.id
                                }
                            }
                        }
                    }
                }
            }
        }

        // ----- page ------------------------------------------------------------------------
        Item {
            id: pageArea

            x: side.width + 40
            y: 16
            width: parent.width - x - 16
            height: parent.height - 32
            clip: true

            property string shown: Panels.settingsPage
            property real p: 1

            Connections {
                target: Panels
                function onSettingsPageChanged() { pageSwap.restart(); }
            }

            SequentialAnimation {
                id: pageSwap
                NumberAnimation { target: pageArea; property: "p"; to: 0; duration: Theme.fast; easing.type: Easing.InCubic }
                ScriptAction { script: pageArea.shown = Panels.settingsPage }
                NumberAnimation { target: pageArea; property: "p"; to: 1; duration: Theme.normal; easing.type: Theme.easing === Easing.Linear ? Easing.OutCubic : Theme.easing; easing.overshoot: Theme.overshoot }
            }

            Flickable {
                anchors.fill: parent
                contentHeight: loader.implicitHeight + 40
                boundsBehavior: Flickable.StopAtBounds
                opacity: Theme.style.key === "pixel" ? Math.round(pageArea.p * 4) / 4 : pageArea.p
                transform: Translate { y: Theme.px(30 * (1 - pageArea.p)) }

                Loader {
                    id: loader
                    width: parent.width
                    source: Qt.resolvedUrl("pages/" + ({
                        style: "StylePage", palette: "PalettePage", layout: "LayoutPage", motion: "MotionPage",
                        notifications: "NotificationsPage", lock: "LockPage", about: "AboutPage"
                    })[pageArea.shown] + ".qml")
                }
            }
        }
    }
}

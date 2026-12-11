import QtQuick
import qs.theme
import qs.components
import qs.services

// Now playing: cover, title, animated progress and transport controls.
Surface {
    id: root

    property bool compact: false

    implicitWidth: 420
    implicitHeight: compact ? 88 : 168

    Item {
        anchors.fill: parent
        anchors.margins: 16

        // Cover: the real art when MPRIS provides it, a style shape otherwise.
        Item {
            id: cover

            width: root.compact ? 56 : 84
            height: width
            anchors.top: parent.top

            MorphShape {
                anchors.fill: parent
                visible: Theme.style.morph && art.status !== Image.Ready
                shape: Media.playing ? "cookie9" : "squircle"
                color: Theme.accentSoft
                spin: Media.playing
                spinDuration: 14000
            }
            Rectangle {
                anchors.fill: parent
                visible: !Theme.style.morph && art.status !== Image.Ready
                radius: Math.min(Theme.radiusControl, width / 2)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.decor0 }
                    GradientStop { position: 1; color: Theme.accent }
                }
                border.width: Theme.borderWidth
                border.color: Theme.outline
            }
            Image {
                id: art

                anchors.fill: parent
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
            }
        }

        Column {
            anchors.left: cover.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 2

            Txt {
                width: parent.width
                role: "title"
                font.family: Theme.fontDisplay
                font.pixelSize: Math.round(Theme.fontSize("title") * (Theme.style.displayScale < 0.8 ? 0.9 : 1.15))
                text: Media.title
            }
            Txt {
                width: parent.width
                role: "label"
                color: Theme.textMuted
                text: Media.artist + (Media.length > 0 ? " · " + Media.fmt(Media.position) + " / " + Media.fmt(Media.length) : "")
            }
        }

        Row {
            visible: root.compact
            anchors.right: parent.right
            anchors.verticalCenter: cover.verticalCenter
            spacing: 6
            IconBtn { icon: Media.playing ? "pause" : "play"; variant: "filled"; size: 44; onClicked: Media.toggle() }
        }

        Column {
            visible: !root.compact
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 10

            Progress {
                width: parent.width
                value: Media.progress
                active: Media.playing
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                IconBtn { icon: "prev"; variant: "ghost"; size: 40; iconSize: 18; tooltip: "Anterior"; onClicked: Media.previous() }
                Btn {
                    icon: Media.playing ? "pause" : "play"
                    width: 72
                    height: 40
                    padding: 0
                    variant: "filled"
                    onClicked: Media.toggle()
                }
                IconBtn { icon: "next"; variant: "ghost"; size: 40; iconSize: 18; tooltip: "Siguiente"; onClicked: Media.next() }
            }
        }
    }
}

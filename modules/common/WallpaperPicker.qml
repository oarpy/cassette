import QtQuick
import Qt.labs.folderlistmodel
import qs.config
import qs.theme

// Thumbnails of the images in Config.wallpaperDir. Picking one sets it as the
// wallpaper and switches to the dynamic palette generated from it by matugen.
Flow {
    id: root

    property int thumbWidth: 150
    readonly property int count: folder.count

    spacing: 10

    Repeater {
        model: FolderListModel {
            id: folder

            folder: "file://" + Config.wallpaperDir
            nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
            showDirs: false
        }

        Item {
            id: thumb

            required property string filePath
            readonly property bool current: Config.wallpaper === filePath && Config.wallpaperMode === "image"

            width: root.thumbWidth
            height: Math.round(root.thumbWidth * 0.625)
            scale: mouse.pressed ? 0.95 : mouse.containsMouse ? 1.03 : 1
            Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack } }

            Rectangle {
                anchors.fill: parent
                radius: Math.min(Theme.radiusControl, 14)
                color: Theme.surfaceLow
                border.width: thumb.current ? 3 : 0
                border.color: Theme.accent
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: thumb.current ? 3 : 0
                    source: "file://" + thumb.filePath
                    sourceSize: Qt.size(root.thumbWidth * 2, root.thumbWidth * 1.25)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Config.wallpaper = thumb.filePath;
                    Config.wallpaperMode = "image";
                    Config.palette = "dynamic";
                    Matugen.generate(thumb.filePath);
                }
            }
        }
    }
}

import QtQuick
import qs.config
import qs.theme

// Cross-fades between style decors (or the wallpaper image) so a style switch
// dissolves the old world into the new one instead of cutting.
Item {
    id: root

    readonly property var decors: ({
        expressive: "decor/ExpressiveDecor.qml",
        pill: "decor/PillDecor.qml",
        glass: "decor/GlassDecor.qml",
        block: "decor/BlockDecor.qml",
        terminal: "decor/TerminalDecor.qml",
        y2k: "decor/Y2kDecor.qml",
        pixel: "decor/PixelDecor.qml",
        clay: "decor/ClayDecor.qml"
    })
    readonly property bool useImage: Config.wallpaperMode === "image" && Config.wallpaper !== ""
    readonly property string wanted: useImage ? "image:" + Config.wallpaper : Theme.style.key
    property string shown: wanted

    onWantedChanged: swap.restart()

    SequentialAnimation {
        id: swap

        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: Theme.normal; easing.type: Easing.InQuad }
        ScriptAction { script: root.shown = root.wanted }
        NumberAnimation { target: stage; property: "opacity"; to: 1; duration: Theme.slow; easing.type: Easing.OutQuad }
    }

    Item {
        id: stage

        anchors.fill: parent

        Loader {
            anchors.fill: parent
            active: !root.shown.startsWith("image:")
            source: active ? Qt.resolvedUrl(root.decors[root.shown] ?? root.decors.expressive) : ""
        }

        Image {
            anchors.fill: parent
            visible: root.shown.startsWith("image:")
            source: visible ? "file://" + root.shown.slice(6) : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(width, height)
        }
    }
}

import QtQuick
import qs.theme
import qs.components
import qs.services

// Bar clock. Click opens the control center.
Item {
    id: root

    property bool compact: false
    property bool vertical: false

    implicitWidth: vertical ? Theme.barSize - 16 : row.implicitWidth + 8
    implicitHeight: vertical ? col.implicitHeight : Theme.barSize - 16

    Row {
        id: row

        visible: !root.vertical
        anchors.centerIn: parent
        spacing: 10

        Row {
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: Time.time.split("")
                Digit {
                    required property string modelData
                    value: modelData
                    pixelSize: Math.round(Theme.fontSize("title") * (Theme.style.displayScale > 1 ? 1.35 : Theme.style.displayScale < 0.7 ? 0.8 : 1.05))
                    family: Theme.fontDisplay
                    weight: Font.Bold
                    color: modelData === ":" ? Theme.accent : Theme.text
                }
            }
        }

        Txt {
            visible: !root.compact
            anchors.verticalCenter: parent.verticalCenter
            role: "label"
            color: Theme.textMuted
            text: Time.dateShort
        }
    }

    Column {
        id: col

        visible: root.vertical
        anchors.centerIn: parent

        Txt { anchors.horizontalCenter: parent.horizontalCenter; role: "title"; font.family: Theme.fontDisplay; text: Time.hours }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; role: "title"; font.family: Theme.fontDisplay; text: Time.minutes; color: Theme.accent }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.toggleControlCenter()
    }
}

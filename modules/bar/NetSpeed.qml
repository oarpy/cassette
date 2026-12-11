import QtQuick
import qs.theme
import qs.components
import qs.services

// Live throughput (down / up).
Row {
    spacing: 10

    Txt {
        anchors.verticalCenter: parent.verticalCenter
        role: "mono"
        color: Theme.textMuted
        text: "↓ " + Network.human(Network.rxRate)
        font.features: { "tnum": 1 }
    }
    Txt {
        anchors.verticalCenter: parent.verticalCenter
        role: "mono"
        color: Theme.textMuted
        text: "↑ " + Network.human(Network.txRate)
        font.features: { "tnum": 1 }
    }
}

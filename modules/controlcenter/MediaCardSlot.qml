import QtQuick
import qs.services
import qs.modules.common

// Media card that collapses away when nothing is playing.
MediaCard {
    visible: Media.available
    height: visible ? implicitHeight : 0
}

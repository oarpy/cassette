import QtQuick
import qs.theme
import qs.components
import qs.services
import qs.modules.common

Surface {
    id: root

    property bool open: false
    property string query: ""
    readonly property bool clipboard: Panels.launcherTab === "clipboard"
    readonly property bool listMode: Theme.style.launcher === "list" || clipboard
    property string category: "Todas"
    property int current: 0

    readonly property var apps: Apps.search(query).filter(a => category === "Todas" || a.category === category)
    readonly property var actions: [
        { name: "Bloquear la sesión", icon: "lock", hint: "Super L", run: () => Power.lock() },
        { name: "Ajustes de cassette", icon: "settings", hint: "", run: () => Panels.openSettings("style") },
        { name: "Cambiar de estilo", icon: "palette", hint: "", run: () => Theme.cycleStyle(1) },
        { name: "Suspender", icon: "sleep", hint: "", run: () => Power.suspend() },
        { name: "Reiniciar", icon: "restart", hint: "", run: () => Power.reboot() }
    ].filter(a => !query || a.name.toLowerCase().includes(query.toLowerCase()))
    readonly property var clips: Clipboard.items.filter(c => !query || c.text.toLowerCase().includes(query.toLowerCase()))
    readonly property var rows: clipboard ? clips.map(c => ({ kind: "clip", item: c, name: c.text, icon: "clipboard", hint: "" }))
        : apps.slice(0, 7).map(a => ({ kind: "app", item: a, name: a.name, icon: a.icon, hint: a.category }))
            .concat(actions.map(a => ({ kind: "action", item: a, name: a.name, icon: a.icon, hint: a.hint })))
    readonly property int count: listMode ? rows.length : apps.length

    implicitHeight: column.implicitHeight + 48

    onOpenChanged: {
        if (open) {
            query = "";
            input.text = "";
            category = "Todas";
            current = 0;
            Clipboard.refresh();
            input.forceActiveFocus();
        }
    }
    onQueryChanged: current = 0

    function activate(i) {
        if (listMode) {
            const r = rows[i];
            if (!r)
                return;
            Panels.launcher = false;
            if (r.kind === "app")
                Apps.launch(r.item);
            else if (r.kind === "clip")
                Clipboard.copy(r.item);
            else
                r.item.run();
        } else if (apps[i]) {
            Panels.launcher = false;
            Apps.launch(apps[i]);
        }
    }

    function move(dx, dy) {
        const cols = listMode ? 1 : 6;
        current = Math.max(0, Math.min(count - 1, current + dx + dy * cols));
    }

    Column {
        id: column

        x: 24
        y: 24
        width: parent.width - 48
        spacing: 16

        // ----- search field ---------------------------------------------------------
        Surface {
            width: parent.width
            height: 60
            level: "high"
            elevated: false
            inset: true
            radius: Math.min(Theme.radiusControl, 30)

            Icon {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 22
                color: Theme.textMuted
            }

            TextInput {
                id: input

                anchors.left: searchIcon.right
                anchors.leftMargin: 14
                anchors.right: tabs.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.text
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentFg
                font.family: Theme.style.launcher === "list" ? Theme.fontDisplay : Theme.fontBody
                font.pixelSize: Theme.style.launcher === "list" ? Math.round(24 * Theme.style.displayScale) : 19
                cursorDelegate: Rectangle {
                    width: Theme.style.key === "terminal" ? 10 : 2
                    color: Theme.accent
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: true
                        NumberAnimation { to: 0; duration: 1; }
                        PauseAnimation { duration: 500 }
                        NumberAnimation { to: 1; duration: 1 }
                        PauseAnimation { duration: 500 }
                    }
                }
                onTextChanged: root.query = text

                Txt {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.clipboard ? "Buscar en el historial" : "Buscar apps, acciones o comandos"
                    color: Theme.textMuted
                    font: input.font
                    opacity: 0.8
                }

                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Escape) {
                        Panels.launcher = false;
                    } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                        root.activate(root.current);
                    } else if (e.key === Qt.Key_Tab) {
                        Panels.launcherTab = root.clipboard ? "apps" : "clipboard";
                    } else if (e.key === Qt.Key_Down) {
                        root.move(0, 1);
                    } else if (e.key === Qt.Key_Up) {
                        root.move(0, -1);
                    } else if (e.key === Qt.Key_Right && !root.listMode) {
                        root.move(1, 0);
                    } else if (e.key === Qt.Key_Left && !root.listMode) {
                        root.move(-1, 0);
                    } else {
                        return;
                    }
                    e.accepted = true;
                }
            }

            Segmented {
                id: tabs

                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 250
                height: 44
                options: [{ value: "apps", label: "Apps" }, { value: "clipboard", label: "Portapapeles" }]
                current: Panels.launcherTab
                onSelected: v => {
                    Panels.launcherTab = v;
                    input.forceActiveFocus();
                }
            }
        }

        // ----- categories (grid mode) -----------------------------------------------
        Row {
            visible: !root.listMode
            spacing: 8

            Repeater {
                model: ["Todas", "Desarrollo", "Internet", "Multimedia", "Sistema"]
                Chip {
                    required property string modelData
                    text: modelData
                    checked: root.category === modelData
                    onClicked: {
                        root.category = modelData;
                        input.forceActiveFocus();
                    }
                }
            }
        }

        // ----- grid ---------------------------------------------------------------------
        GridView {
            id: grid

            visible: !root.listMode
            width: parent.width
            height: Math.min(2, Math.ceil(count / 6)) * cellHeight || cellHeight
            cellWidth: width / 6
            cellHeight: 122
            clip: true
            interactive: false
            model: root.apps
            currentIndex: root.current

            highlight: Surface {
                level: "soft"
                elevated: false
                radius: Theme.radiusControl
            }
            highlightMoveDuration: Theme.fast

            delegate: Item {
                id: tile

                required property var modelData
                required property int index

                width: grid.cellWidth
                height: grid.cellHeight
                opacity: 0
                scale: 0.6

                // Staggered entrance, replayed whenever results change.
                SequentialAnimation {
                    running: true
                    PauseAnimation { duration: Math.min(tile.index, 12) * Math.max(10, Theme.fast / 6) }
                    ParallelAnimation {
                        NumberAnimation { target: tile; property: "opacity"; to: 1; duration: Theme.normal }
                        NumberAnimation { target: tile; property: "scale"; to: 1; duration: Theme.normal; easing.type: Theme.easing === Easing.Linear ? Easing.OutCubic : Easing.OutBack; easing.overshoot: Theme.overshoot }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    AppIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        size: 60
                        app: tile.modelData
                        highlighted: tile.index === root.current
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: grid.cellWidth - 12
                        horizontalAlignment: Text.AlignHCenter
                        role: "label"
                        text: tile.modelData.name
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.current = tile.index
                    onClicked: root.activate(tile.index)
                }
            }
        }

        // ----- list ----------------------------------------------------------------------
        ListView {
            id: list

            visible: root.listMode
            width: parent.width
            height: Math.min(8, Math.max(1, count)) * 52
            clip: true
            model: root.rows
            currentIndex: root.current
            interactive: count > 8
            highlight: Surface {
                level: "accent"
                elevated: false
                radius: Theme.radiusControl
            }
            highlightMoveDuration: Theme.fast
            highlightResizeDuration: 0

            delegate: Item {
                id: row

                required property var modelData
                required property int index
                readonly property bool selected: index === root.current

                width: list.width
                height: 52
                opacity: 0
                x: -20

                SequentialAnimation {
                    running: true
                    PauseAnimation { duration: Math.min(row.index, 10) * Math.max(10, Theme.fast / 5) }
                    ParallelAnimation {
                        NumberAnimation { target: row; property: "opacity"; to: 1; duration: Theme.normal }
                        NumberAnimation { target: row; property: "x"; to: 0; duration: Theme.normal; easing.type: Easing.OutCubic }
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 16
                    spacing: 14

                    Txt {
                        visible: Theme.style.key === "terminal"
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.selected ? ">" : " "
                        role: "mono"
                        color: row.selected ? Theme.accentFg : Theme.text
                    }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: row.modelData.icon || "apps"
                        size: 20
                        color: row.selected ? Theme.accentFg : Theme.text
                    }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        width: list.width - 220
                        role: "title"
                        text: row.modelData.name
                        color: row.selected ? Theme.accentFg : Theme.text
                    }
                }

                Txt {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    role: "mono"
                    text: row.modelData.kind === "action" ? (row.modelData.hint || "acción") : row.modelData.hint
                    color: row.selected ? Theme.accentFg : Theme.textMuted
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.current = row.index
                    onClicked: root.activate(row.index)
                }
            }
        }

        Txt {
            visible: root.count === 0
            role: "body"
            color: Theme.textMuted
            text: "Nada coincide con «" + root.query + "»."
        }

        Row {
            spacing: 18
            Txt { role: "caption"; color: Theme.textMuted; text: "↑↓←→ moverse" }
            Txt { role: "caption"; color: Theme.textMuted; text: "Intro abrir" }
            Txt { role: "caption"; color: Theme.textMuted; text: "Tab pestaña" }
            Txt { role: "caption"; color: Theme.textMuted; text: "Esc cerrar" }
        }
    }
}

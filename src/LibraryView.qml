import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

ColumnLayout {
    id: root
    required property var win
    objectName: "library"
    spacing: 0
    property string query: ""
    property string genreFilter: ""

    function play(path) {
        win.picking = false
        win.paused = false
        win.flow.playPath(path)
    }

    readonly property var shown: {
        const q = query.toLowerCase()
        const tracks = backend.library.tracks
        const out = []
        for (let i = 0; i < tracks.length; ++i) {
            const track = tracks[i]
            if (genreFilter !== "" && track.genre !== genreFilter)
                continue
            if (q !== "") {
                const title = String(track.title).toLowerCase()
                const genre = String(win.genreNames[track.genre] || track.genre).toLowerCase()
                if (!title.includes(q) && !genre.includes(q))
                    continue
            }
            out.push(track)
        }
        return out
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 36
        Layout.rightMargin: 36
        Layout.topMargin: 28
        Layout.bottomMargin: 4
        spacing: 12

        Label {
            text: qsTr("Your Library")
            font.pixelSize: 32
            font.weight: Font.Bold
            color: theme.foreground
        }
        Item { Layout.fillWidth: true }
        Label {
            font.pixelSize: 13
            color: win.muted
            text: qsTr("%Ln tracks", "", root.shown.length)
        }
        ToolButton {
            display: AbstractButton.TextBesideIcon
            icon.source: "qrc:/icons/folder.svg"
            icon.color: theme.foreground
            icon.width: 18
            icon.height: 18
            text: qsTr("Open folder")
            onClicked: backend.library.openFolder()
        }
    }

    TextField {
        Layout.fillWidth: true
        Layout.leftMargin: 36
        Layout.rightMargin: 36
        Layout.maximumWidth: 420
        placeholderText: qsTr("Search tunes")
        Material.accent: theme.accent
        color: theme.foreground
        onTextChanged: root.query = text
        onActiveFocusChanged: win.searching = activeFocus
    }

    Flickable {
        Layout.fillWidth: true
        Layout.leftMargin: 28
        Layout.rightMargin: 28
        Layout.topMargin: 8
        Layout.preferredHeight: chipRow.implicitHeight
        contentWidth: chipRow.implicitWidth
        contentHeight: chipRow.implicitHeight
        flickableDirection: Flickable.HorizontalFlick
        clip: true

        Row {
            id: chipRow
            spacing: 8

            component Chip: Rectangle {
                property string label
                property bool current: false
                signal picked()
                implicitWidth: chipLabel.implicitWidth + 28
                implicitHeight: 32
                radius: theme.radius
                color: current ? theme.accent : Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.08)
                Label {
                    id: chipLabel
                    anchors.centerIn: parent
                    text: label
                    font.pixelSize: 13
                    color: current ? theme.accentForeground : theme.foreground
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: picked() }
            }

            Chip {
                label: qsTr("All")
                current: root.genreFilter === ""
                onPicked: root.genreFilter = ""
            }
            Repeater {
                model: win.flow.genres
                delegate: Chip {
                    required property string modelData
                    visible: {
                        const tracks = backend.library.tracks
                        for (let i = 0; i < tracks.length; ++i)
                            if (tracks[i].genre === modelData)
                                return true
                        return false
                    }
                    label: win.genreNames[modelData] || modelData
                    current: root.genreFilter === modelData
                    onPicked: root.genreFilter = modelData
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.leftMargin: 28
        Layout.rightMargin: 28
        Layout.bottomMargin: 24
        radius: theme.radius
        color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.72)
        border.color: win.line
        border.width: 1

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 8
            clip: true
            model: root.shown
            spacing: 2
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property string path: modelData.path
                readonly property bool playing: win.flow.track.toString().endsWith(path)
                width: list.width
                height: 56
                radius: Math.min(6, theme.radius)
                color: rowHover.hovered || playing ? Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.06)
                                                   : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 10
                    spacing: 14

                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: Math.min(6, theme.radius)
                        color: playing ? theme.accent : Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.25)
                        Label {
                            anchors.centerIn: parent
                            text: playing ? "♪" : "♫"
                            font.pixelSize: 18
                            color: playing ? theme.accentForeground : theme.foreground
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Label {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: modelData.title
                            font.pixelSize: 15
                            font.weight: Font.Medium
                            color: playing ? theme.accent : theme.foreground
                        }
                        Label {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            color: win.muted
                            text: {
                                const parts = [win.genreNames[modelData.genre] || modelData.genre]
                                if (modelData.bpm > 0)
                                    parts.push(qsTr("%L1 BPM").arg(modelData.bpm))
                                if (modelData.key !== "")
                                    parts.push(modelData.key)
                                return parts.join(" · ")
                            }
                        }
                    }
                }
                HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: root.play(row.path) }
            }
        }

        Label {
            anchors.centerIn: parent
            visible: root.shown.length === 0
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            width: parent.width - 48
            font.pixelSize: 15
            color: win.muted
            text: backend.library.count === 0
                  ? qsTr("Tunes you flow to appear here as MP3 files. Play a genre to start.")
                  : qsTr("Nothing matches.")
        }
    }
}
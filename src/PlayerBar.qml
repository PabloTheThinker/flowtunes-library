import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

Rectangle {
    id: bar
    required property var win
    objectName: "playerBar"

    implicitHeight: 88
    color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.96)

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.08)
    }

    component IconButton: ToolButton {
        id: iconButton
        property string glyph
        property string key
        property bool main: false
        property bool lit: false
        readonly property color ink: main ? theme.accentForeground : (hovered || lit) ? theme.accent : theme.foreground
        implicitWidth: main ? 52 : 40
        implicitHeight: implicitWidth
        padding: 0
        focusPolicy: Qt.NoFocus
        display: AbstractButton.IconOnly
        icon.source: "qrc:/icons/" + glyph + ".svg"
        icon.width: main ? 24 : 20
        icon.height: main ? 24 : 20
        icon.color: ink
        opacity: enabled ? 1 : 0.35
        background: Rectangle {
            radius: width / 2
            color: iconButton.main ? theme.accent : "transparent"
            opacity: iconButton.main && iconButton.hovered ? 0.88 : 1
        }
        ToolTip.visible: hovered
        ToolTip.text: key === "" ? text : text + "  " + key
        ToolTip.delay: 300
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 16
        LayoutMirroring.enabled: win.rightToLeft
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            Layout.preferredWidth: Math.min(320, bar.width * 0.28)
            Layout.fillHeight: true
            spacing: 2
            Label {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: win.flow.title || " "
                font.pixelSize: 14
                font.weight: Font.DemiBold
                color: theme.foreground
            }
            Label {
                Layout.fillWidth: true
                elide: Text.ElideRight
                font.pixelSize: 12
                color: win.muted
                text: win.genreNames[win.flow.genre] || ""
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.maximumWidth: 520
            Layout.alignment: Qt.AlignHCenter
            spacing: 6

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 20
                LayoutMirroring.enabled: false

                IconButton {
                    objectName: "genres"
                    glyph: "genres"
                    key: "G"
                    text: qsTr("Genres")
                    onClicked: {
                        win.section = "home"
                        win.picking = true
                    }
                }
                IconButton {
                    objectName: "previous"
                    glyph: "previous"
                    key: ""
                    enabled: win.player && win.player.duration > 0
                    text: qsTr("Previous")
                    onClicked: win.player.seek(0)
                }
                IconButton {
                    objectName: "playPause"
                    main: true
                    glyph: win.paused ? "play" : "pause"
                    key: "Space"
                    visible: win.flow.error === "" && !win.blocked
                    enabled: !win.waiting
                    text: win.paused ? qsTr("Play") : qsTr("Pause")
                    onClicked: win.paused = !win.paused
                }
                Button {
                    objectName: "retry"
                    visible: win.flow.error !== "" || win.blocked
                    flat: false
                    highlighted: true
                    Material.roundedScale: theme.radius
                    text: !win.blocked || win.models.blockers.length === 0 ? qsTr("Try again")
                        : qsTr("Stop %1 and play").arg(win.models.blockers.join(", "))
                    onClicked: win.again()
                }
                IconButton {
                    objectName: "next"
                    glyph: "next"
                    key: "N"
                    enabled: !win.waiting && win.flow.error === ""
                    text: qsTr("Next")
                    onClicked: win.flow.next()
                }
                IconButton {
                    objectName: "lyricsButton"
                    glyph: "lyrics"
                    key: "K"
                    lit: win.lyricsOpen
                    enabled: win.flow.track.toString() !== ""
                    text: qsTr("Show or hide the lyrics")
                    onClicked: win.lyricsOpen = !win.lyricsOpen
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Label {
                    objectName: "elapsed"
                    font.pixelSize: 11
                    color: win.muted
                    text: win.clock(win.player ? win.player.position : 0)
                }
                Item {
                    id: seek
                    Layout.fillWidth: true
                    implicitHeight: 16
                    readonly property real fraction: win.player && win.player.duration > 0 ? win.player.position / win.player.duration : 0

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: seekHover.hovered ? 6 : 4
                        radius: height / 2
                        color: Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.18)
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width * seek.fraction)
                        height: seekHover.hovered ? 6 : 4
                        radius: height / 2
                        color: theme.accent
                    }
                    HoverHandler { id: seekHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler {
                        onTapped: (point) => {
                            if (win.player && win.player.duration > 0)
                                win.player.seek(Math.max(0, Math.min(1, point.position.x / seek.width)))
                        }
                    }
                }
                Label {
                    font.pixelSize: 11
                    color: win.muted
                    text: win.clock(win.player ? win.player.duration : 0)
                }
            }
        }

        ColumnLayout {
            Layout.preferredWidth: Math.min(220, bar.width * 0.22)
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideLeft
                font.pixelSize: 12
                color: theme.foreground
                visible: win.flow.bpm > 0 || win.flow.key !== ""
                text: {
                    const parts = []
                    if (win.flow.bpm > 0)
                        parts.push(qsTr("%L1 BPM").arg(win.flow.bpm))
                    if (win.flow.key !== "")
                        parts.push(win.flow.key)
                    return parts.join("  ·  ")
                }
            }
            Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                font.pixelSize: 11
                color: theme.accent
                visible: win.flow.track.toString() !== ""
                text: qsTr("Saved as MP3")
            }
        }
    }
}
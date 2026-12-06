import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

// Full-height navigation: a darker strip, theme-colored icons, one item selected.
Rectangle {
    id: root
    required property string section
    property string nowPlaying: ""
    signal navigate(string section)
    signal openNowPlaying()

    implicitWidth: 232
    color: Qt.darker(theme.background, theme.light ? 1.04 : 1.35)

    component NavRow: Item {
        id: row
        required property string glyph
        required property string label
        required property string target
        readonly property bool current: root.section === target
        readonly property color ink: current ? theme.foreground
                                              : Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.72)
        property bool hovered: false

        Layout.fillWidth: true
        Layout.leftMargin: 12
        Layout.rightMargin: 12
        implicitHeight: 40

        // Same box as the icon and the label, so the highlight can't sit apart from them.
        Rectangle {
            anchors.fill: parent
            radius: theme.radius
            color: row.current ? Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.28)
                                : row.hovered ? Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.08)
                                              : "transparent"
        }
        Image {
            id: glyphImage
            opacity: 0
            width: 18
            height: 18
            source: "qrc:/icons/" + row.glyph + ".svg"
            sourceSize: Qt.size(36, 36)
        }
        Row {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
            ColorOverlay {
                width: 18
                height: 18
                anchors.verticalCenter: parent.verticalCenter
                source: glyphImage
                color: row.ink
            }
            Label {
                width: parent.width - 18 - parent.spacing
                height: parent.height
                text: row.label
                font.pixelSize: 14
                font.weight: row.current ? Font.DemiBold : Font.Medium
                color: row.ink
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
        HoverHandler {
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: row.hovered = hovered
        }
        TapHandler { onTapped: root.navigate(row.target) }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 22
        anchors.bottomMargin: 16
        spacing: 4

        Label {
            Layout.leftMargin: 22
            Layout.rightMargin: 16
            Layout.bottomMargin: 14
            text: "Flowtunes"
            font.pixelSize: 20
            font.weight: Font.Bold
            color: theme.foreground
        }
        NavRow { glyph: "home"; label: qsTr("Home"); target: "home" }
        NavRow { glyph: "library"; label: qsTr("Your Library"); target: "library" }
        Item { Layout.fillHeight: true }
        Item {
            Layout.fillWidth: true
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            Layout.bottomMargin: 8
            implicitHeight: 52
            visible: root.nowPlaying !== ""

            Rectangle {
                anchors.fill: parent
                radius: theme.radius
                color: nowHover.hovered ? Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.22)
                                         : Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.06)
            }
            Column {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                anchors.topMargin: 8
                anchors.bottomMargin: 8
                spacing: 2
                Label {
                    text: qsTr("Now playing")
                    font.pixelSize: 11
                    color: theme.accent
                }
                Label {
                    width: parent.width
                    text: root.nowPlaying
                    elide: Text.ElideRight
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: theme.foreground
                }
            }
            HoverHandler { id: nowHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: root.openNowPlaying() }
        }
        Label {
            Layout.fillWidth: true
            Layout.leftMargin: 22
            Layout.rightMargin: 16
            wrapMode: Text.WordWrap
            font.pixelSize: 11
            lineHeight: 1.25
            color: Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.5)
            text: qsTr("Every tune is saved as an MP3 in your Music folder.")
        }
    }

    // Hairline against the main pane, not a box around the sidebar.
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, theme.light ? 0.12 : 0.08)
    }
}
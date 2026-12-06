import QtQuick
import QtQuick.Controls

// Spotify-style words: the line being sung is bright, the rest stay readable,
// and a tap jumps the tune to that line. The model doesn't timestamp each
// line, so the lines share the tune evenly from start to end.
Item {
    id: root
    property string lyrics
    property int position: 0
    property int duration: 0
    signal seek(real fraction)

    function parsed() {
        const rows = []
        for (const raw of lyrics.split(/\r\n|\n|\r/)) {
            const text = raw.trim()
            if (text === "")
                continue
            // A section mark on its own line, or a mark followed by words on the same line.
            const marked = text.match(/^(\[[^\]]*\])\s*(.*)$/)
            if (marked) {
                rows.push({ words: marked[1], header: true })
                if (marked[2] !== "")
                    rows.push({ words: marked[2], header: false })
            } else {
                rows.push({ words: text, header: false })
            }
        }
        return rows
    }
    readonly property var rows: parsed()
    readonly property int sungCount: {
        let n = 0
        for (let i = 0; i < rows.length; ++i)
            if (!rows[i].header)
                ++n
        return n
    }
    // Which sung line the playhead is on, then where that sits in the full list.
    readonly property int sungAt: sungCount === 0 || duration <= 0 ? 0
                                  : Math.min(sungCount - 1, Math.floor(position / duration * sungCount))
    readonly property int current: {
        let seen = 0
        for (let i = 0; i < rows.length; ++i) {
            if (rows[i].header)
                continue
            if (seen === sungAt)
                return i
            ++seen
        }
        return 0
    }
    readonly property string currentLine: current >= 0 && current < rows.length && !rows[current].header ? rows[current].words : ""

    onCurrentChanged: if (list.count > 0) list.positionViewAtIndex(current, ListView.Contain)

    ListView {
        id: list
        anchors.fill: parent
        clip: true
        model: root.rows
        spacing: 10
        boundsBehavior: Flickable.StopAtBounds
        // Keep lines above and below the one on screen built, so a scroll never skips a word.
        cacheBuffer: 2000
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        delegate: Item {
            id: line
            required property int index
            required property var modelData
            width: list.width
            // The wrapped height, not the single-line one, so a long line isn't cut off.
            implicitHeight: words.contentHeight

            Label {
                id: words
                width: parent.width - 32
                anchors.horizontalCenter: parent.horizontalCenter
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
                elide: Text.ElideNone
                text: line.modelData.words
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: line.modelData.header ? 13 : line.index === root.current ? 22 : 17
                font.weight: line.index === root.current && !line.modelData.header ? Font.Bold : Font.Normal
                color: line.modelData.header ? Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, 0.55)
                       : line.index === root.current ? theme.foreground
                       : Qt.rgba(theme.foreground.r, theme.foreground.g, theme.foreground.b, line.index < root.current ? 0.62 : 0.82)
                Behavior on color { ColorAnimation { duration: 180 } }
            }
            HoverHandler { cursorShape: line.modelData.header ? Qt.ArrowCursor : Qt.PointingHandCursor }
            TapHandler {
                enabled: !line.modelData.header && root.sungCount > 0
                onTapped: {
                    let seen = 0
                    for (let i = 0; i < line.index; ++i)
                        if (!root.rows[i].header)
                            ++seen
                    root.seek(seen / root.sungCount)
                }
            }
        }
    }
}

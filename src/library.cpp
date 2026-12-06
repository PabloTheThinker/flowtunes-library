#include "library.h"

#include <QDesktopServices>
#include <QMetaObject>
#include <QDir>
#include <QFileInfo>
#include <QUrl>

#include <algorithm>

#include "flow.h"
#include "genres.h"

Library::Library(Flow *flow, QObject *parent) : QObject(parent), m_flow(flow) {
    m_folder = m_flow->folder("lofi");
    m_folder = QFileInfo(m_folder).dir().absolutePath();
    scan();
    connect(m_flow, &Flow::changed, this, [this] {
        QMetaObject::invokeMethod(this, "refresh", Qt::QueuedConnection);
    });
}

void Library::refresh() {
    m_folder = QFileInfo(m_flow->folder("lofi")).dir().absolutePath();
    scan();
}

void Library::scan() {
    QVariantList next;
    for (const QString &id : Genres::ids()) {
        const QDir tunes(m_flow->folder(id));
        if (!tunes.exists())
            continue;
        const QFileInfoList files = tunes.entryInfoList({"*.mp3"}, QDir::Files, QDir::Time);
        for (const QFileInfo &file : files) {
            const QString name = file.fileName();
            next << QVariantMap{{"path", file.absoluteFilePath()},
                                {"title", Flow::titleOf(file.absoluteFilePath()).isEmpty()
                                              ? name.section('.', 0, -2)
                                              : Flow::titleOf(file.absoluteFilePath())},
                                {"genre", id},
                                {"bpm", Flow::bpmOf(name)},
                                {"key", Flow::keyOf(name)},
                                {"modified", file.lastModified().toMSecsSinceEpoch()}};
        }
    }
    std::stable_sort(next.begin(), next.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value("modified").toLongLong() > b.toMap().value("modified").toLongLong();
    });
    if (next == m_tracks)
        return;
    m_tracks = next;
    emit changed();
}

void Library::openFolder() {
    if (!m_folder.isEmpty())
        QDesktopServices::openUrl(QUrl::fromLocalFile(m_folder));
}

void Library::reveal(const QString &path) {
    const QFileInfo file(path);
    if (file.exists())
        QDesktopServices::openUrl(QUrl::fromLocalFile(file.absolutePath()));
}
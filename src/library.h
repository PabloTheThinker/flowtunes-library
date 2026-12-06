#pragma once

#include <QObject>
#include <QVariantList>

class Flow;

// Every tune Flowtunes keeps on disk, for the library in the window.
class Library : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString folder READ folder NOTIFY changed)
    Q_PROPERTY(QVariantList tracks READ tracks NOTIFY changed)
    Q_PROPERTY(int count READ count NOTIFY changed)

public:
    explicit Library(Flow *flow, QObject *parent = nullptr);

    QString folder() const { return m_folder; }
    QVariantList tracks() const { return m_tracks; }
    int count() const { return m_tracks.size(); }

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void openFolder();
    Q_INVOKABLE void reveal(const QString &path);

signals:
    void changed();

private:
    void scan();

    Flow *m_flow;
    QString m_folder;
    QVariantList m_tracks;
};
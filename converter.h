#pragma once
#include <QObject>
#include <QString>
#include <QProcess>
class QProcess;
class Converter : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
public:
    explicit Converter(QObject *parent = nullptr);
    bool running() const { return m_running; }
    QString status() const { return m_status; }
    Q_INVOKABLE void convert(const QString &input, const QString &output, const QString &sourceFormat, const QString &targetFormat, const QString &pageSize, const QString &fontSize, const QString &margin, const QString &layoutMode);
    Q_INVOKABLE QString suggestedOutput(const QString &input, const QString &targetFormat) const;
signals:
    void runningChanged();
    void statusChanged();
    void finished(bool success, const QString &message, const QString &outputPath);
private slots:
    void processFinished(int exitCode, QProcess::ExitStatus exitStatus);
private:
    void setStatus(const QString &value);
    QString m_outputPath, m_status = QStringLiteral("就绪");
    bool m_running = false;
    QProcess *m_process = nullptr;
};

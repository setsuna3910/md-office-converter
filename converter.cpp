#include "converter.h"
#include <QFileInfo>
#include <QDir>
#include <QProcess>
#include <QStandardPaths>
#include <QCoreApplication>
#include <QFileInfo>
Converter::Converter(QObject *parent) : QObject(parent), m_process(new QProcess(this)) { connect(m_process, &QProcess::finished, this, &Converter::processFinished); }
void Converter::setStatus(const QString &value) { if (m_status == value) return; m_status = value; emit statusChanged(); }
QString Converter::suggestedOutput(const QString &input, const QString &targetFormat) const { if (input.isEmpty()) return {}; QFileInfo i(input); QString e = targetFormat == "docx" ? "docx" : targetFormat; return i.dir().filePath(i.completeBaseName() + "." + e); }
void Converter::convert(const QString &input, const QString &output, const QString &sourceFormat, const QString &targetFormat, const QString &pageSize, const QString &fontSize, const QString &margin, const QString &layoutMode) {
    if (m_running) return;
    if (input.isEmpty() || output.isEmpty()) { emit finished(false, QStringLiteral("请选择输入文件和输出位置"), {}); return; }
    QString program; QStringList args;
    if (sourceFormat == "pdf" && targetFormat == "md") {
        program = QStandardPaths::findExecutable("pdftotext");
        if (program.isEmpty()) {
            const QString bundled = QDir(QCoreApplication::applicationDirPath()).filePath(
#ifdef Q_OS_WIN
                "tools/pdftotext.exe"
#else
                "tools/pdftotext"
#endif
            );
            if (QFileInfo::exists(bundled)) program = bundled;
        }
        if (program.isEmpty()) { emit finished(false, QStringLiteral("未找到 PDF 文本引擎，请将 pdftotext 放入程序目录的 tools 文件夹"), {}); return; }
        args << "-layout" << input << output;
    } else {
        program = QStandardPaths::findExecutable("pandoc");
        if (program.isEmpty()) { emit finished(false, QStringLiteral("未找到 pandoc，请先安装"), {}); return; }
        args << input << "-o" << output;
        if (targetFormat == "pdf") {
            args << "--pdf-engine=xelatex" << "-V" << ("papersize=" + pageSize.toLower()) << "-V" << ("fontsize=" + fontSize) << "-V" << ("geometry:margin=" + margin);
            if (layoutMode == "tiled") args << "-V" << "classoption=twocolumn";
        }
        if (sourceFormat == "docx" && targetFormat == "md") args << "--wrap=none";
    }
    m_outputPath = output; m_running = true; emit runningChanged(); setStatus("正在转换…"); m_process->setProgram(program); m_process->setArguments(args); m_process->start();
}
void Converter::processFinished(int exitCode, QProcess::ExitStatus exitStatus) {
    m_running = false; emit runningChanged(); QString error = QString::fromLocal8Bit(m_process->readAllStandardError()).trimmed();
    if (exitStatus == QProcess::NormalExit && exitCode == 0) { setStatus("转换完成"); emit finished(true, "文件已生成", m_outputPath); }
    else { setStatus("转换失败"); if (error.isEmpty()) error = "外部转换程序返回错误"; emit finished(false, error, {}); }
}

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtQuickControls2/QQuickStyle>
#include <QQuickWindow>
#include "converter.h"
int main(int argc, char *argv[]) { QQuickWindow::setDefaultAlphaBuffer(false); QGuiApplication app(argc, argv); app.setApplicationName("文档转换器"); app.setDesktopFileName("md-office-converter"); QQuickStyle::setStyle("Material"); QQmlApplicationEngine engine; Converter converter; engine.rootContext()->setContextProperty("converter", &converter); engine.load(QUrl("qrc:/qml/Main.qml")); if (engine.rootObjects().isEmpty()) return 1; return app.exec(); }

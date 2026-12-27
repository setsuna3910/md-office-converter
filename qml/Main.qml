import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import QtQuick.Dialogs

ApplicationWindow {
    id: root
    visible: true
    width: 1040
    height: 680
    minimumWidth: 900
    minimumHeight: 600
    title: "文档转换器"
    color: root.pageColor
    opacity: 1.0
    background: Rectangle { color: root.pageColor }
    Material.theme: root.darkTheme ? Material.Dark : Material.Light
    Material.accent: Material.Blue

    property string inputPath: ""
    property string outputPath: ""
    property string sourceFormat: "md"
    property string targetFormat: "docx"
    property string pageSize: "A4"
    property string fontSize: "11pt"
    property string margin: "2cm"
    property string layoutMode: "stacked"
    property bool windowStacked: false
    property bool compactLayout: width < 900
    property bool darkTheme: false
    property color pageColor: darkTheme ? "#202124" : "#f7f9fc"
    property color surfaceColor: darkTheme ? "#292a2d" : "#ffffff"
    property color borderColor: darkTheme ? "#45464b" : "#e8eaed"
    property color mainTextColor: darkTheme ? "#f1f3f4" : "#202124"
    property color secondaryTextColor: darkTheme ? "#bdc1c6" : "#5f6368"

    function setInputFile(path) {
        root.inputPath = path
        root.sourceFormat = path.toLowerCase().endsWith(".pdf") ? "pdf" : (path.toLowerCase().endsWith(".docx") ? "docx" : "md")
        outputField.text = converter.suggestedOutput(root.inputPath, root.targetFormat)
    }

    FileDialog {
        id: inputDialog
        title: "选择输入文件"
        nameFilters: ["支持的文件 (*.md *.markdown *.docx *.pdf)", "所有文件 (*)"]
        onAccepted: {
            root.inputPath = selectedFile.toString().replace("file://", "")
            root.sourceFormat = root.inputPath.toLowerCase().endsWith(".pdf") ? "pdf" : (root.inputPath.toLowerCase().endsWith(".docx") ? "docx" : "md")
            outputField.text = converter.suggestedOutput(root.inputPath, root.targetFormat)
        }
    }
    FileDialog {
        id: outputDialog
        title: "选择输出文件"
        fileMode: FileDialog.SaveFile
        onAccepted: {
            root.outputPath = selectedFile.toString().replace("file://", "")
            outputField.text = root.outputPath
        }
    }
    Connections {
        target: converter
        function onFinished(success, message, path) {
            notice.text = message
            notice.color = success ? "#188038" : "#d93025"
            if (success) root.outputPath = path
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 228
            color: root.surfaceColor
            border.color: root.borderColor

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 24
                RowLayout {
                    Layout.fillWidth: true
                    Rectangle { width: 36; height: 36; radius: 18; color: "#1a73e8"; Label { anchors.centerIn: parent; text: "↔"; color: "white"; font.pixelSize: 22; font.bold: true } }
                    ColumnLayout { spacing: 0; Label { text: "文档转换器"; font.pixelSize: 16; font.bold: true; color: root.mainTextColor }
Label { text: "LOCAL WORKSPACE"; font.pixelSize: 9; color: "#80868b" } }
                }
                Label { text: "工作区"; color: "#80868b"; font.pixelSize: 12; leftPadding: 10 }
                Rectangle { Layout.fillWidth: true; height: 42; radius: 21; color: "#e8f0fe"; RowLayout { anchors.fill: parent; anchors.leftMargin: 16; spacing: 12; Label { text: "⇄"; color: "#1a73e8"; font.pixelSize: 19 }
Label { text: "格式转换"; color: "#174ea6"; font.bold: true } } }
                Rectangle { Layout.fillWidth: true; height: 42; radius: 21; color: "transparent"; RowLayout { anchors.fill: parent; anchors.leftMargin: 16; spacing: 12; Label { text: "◷"; color: root.secondaryTextColor; font.pixelSize: 19 }
Label { text: "转换记录"; color: root.secondaryTextColor } } }
                Item { Layout.fillHeight: true }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#e8eaed" }
                Label { text: "pandoc 本地引擎"; color: "#80868b"; font.pixelSize: 11; leftPadding: 10 }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 72
                color: root.surfaceColor
                border.color: root.borderColor
                RowLayout { anchors.fill: parent; anchors.leftMargin: 34; anchors.rightMargin: 34; Label { text: "格式转换"; font.pixelSize: 22; font.bold: true; color: root.mainTextColor }
Item { Layout.fillWidth: true }
Label { text: root.darkTheme ? "深色" : "浅色"; color: root.secondaryTextColor }
Switch { checked: root.darkTheme; onToggled: root.darkTheme = checked }
Label { text: converter.running ? "正在处理" : "就绪"; color: converter.running ? "#1a73e8" : "#188038" } }
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ColumnLayout {
                    width: parent.width
                    anchors.margins: 34
                    spacing: 18

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 1
                        columnSpacing: 18
                        rowSpacing: 18
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 650
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: root.compactLayout ? 700 : 570
                            Layout.minimumHeight: 480
                            radius: 12
                            color: root.surfaceColor
                            border.width: 0
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 24
                                spacing: 18
                                Label { text: "转换文件"; font.pixelSize: 18; font.bold: true; color: root.mainTextColor }
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 62
                                    radius: 8
                                    color: dropArea.containsDrag ? "#d2e3fc" : "#f8fafd"
                                    border.color: dropArea.containsDrag ? "#1a73e8" : "#c9d7ee"
                                    border.width: 1
                                    Label { anchors.centerIn: parent; text: dropArea.containsDrag ? "松开以导入文件" : "将 PDF、Markdown 或 Word 文件拖到这里"; color: root.secondaryTextColor }
                                    DropArea {
                                        id: dropArea
                                        anchors.fill: parent
                                        onDropped: {
                                            if (drop.hasUrls && drop.urls.length > 0)
                                                root.setInputFile(drop.urls[0].toString().replace("file://", ""))
                                        }
                                    }
                                }
                                GridLayout { Layout.fillWidth: true; columns: root.compactLayout ? 2 : 4; columnSpacing: 12; rowSpacing: 8; Label { text: "从"; color: root.secondaryTextColor; Layout.preferredWidth: 24 }
ComboBox { id: sourceCombo; Layout.fillWidth: true; model: ["Markdown", "Word (.docx)", "PDF"]; currentIndex: root.sourceFormat === "pdf" ? 2 : (root.sourceFormat === "docx" ? 1 : 0); onActivated: root.sourceFormat = ["md", "docx", "pdf"][currentIndex] }
Label { text: "到"; color: root.secondaryTextColor; Layout.preferredWidth: 24 }
ComboBox { id: targetCombo; Layout.fillWidth: true; model: ["Markdown", "Word (.docx)", "PDF"]; currentIndex: root.targetFormat === "pdf" ? 2 : (root.targetFormat === "md" ? 0 : 1); onActivated: { root.targetFormat = ["md", "docx", "pdf"][currentIndex]; outputField.text = converter.suggestedOutput(root.inputPath, root.targetFormat) } } }
                                Label { text: "输入文件"; color: root.secondaryTextColor; font.pixelSize: 12 }
                                RowLayout { Layout.fillWidth: true; TextField { id: inputField; Layout.fillWidth: true; placeholderText: "选择 .md、.docx 或 .pdf 文件"; text: root.inputPath; readOnly: true }
Button { text: "选择文件"; onClicked: inputDialog.open() } }
                                Label { text: "输出位置"; color: root.secondaryTextColor; font.pixelSize: 12 }
                                RowLayout { Layout.fillWidth: true; TextField { id: outputField; Layout.fillWidth: true; placeholderText: "输出文件路径"; onTextChanged: root.outputPath = text }
Button { text: "另存为"; onClicked: outputDialog.open() } }
                                Label { text: "排版选项"; font.pixelSize: 16; font.bold: true; color: root.mainTextColor }
                                GridLayout { Layout.fillWidth: true; columns: width < 560 ? 1 : 3; columnSpacing: 16; rowSpacing: 10;
                                    ColumnLayout { Layout.fillWidth: true; spacing: 6; Label { text: "纸张"; color: root.secondaryTextColor }
ComboBox { Layout.fillWidth: true; Layout.preferredHeight: 48; model: ["A4", "A5", "Letter"]; onActivated: root.pageSize = currentText } }
                                    ColumnLayout { Layout.fillWidth: true; spacing: 6; Label { text: "字号"; color: root.secondaryTextColor }
ComboBox { Layout.fillWidth: true; Layout.preferredHeight: 48; model: ["10pt", "11pt", "12pt", "14pt"]; currentIndex: 1; onActivated: root.fontSize = currentText } }
                                    ColumnLayout { Layout.fillWidth: true; spacing: 6; Label { text: "页边距"; color: root.secondaryTextColor }
ComboBox { Layout.fillWidth: true; Layout.preferredHeight: 48; model: ["1.5cm", "2cm", "2.5cm", "3cm"]; currentIndex: 1; onActivated: root.margin = currentText } }
                                }
                                RowLayout { Layout.fillWidth: true; Label { text: "版式"; color: root.secondaryTextColor } Label { text: root.layoutMode === "tiled" ? "平铺（双栏）" : "堆叠（单栏）"; color: root.mainTextColor; Layout.fillWidth: true } Switch { checked: root.layoutMode === "tiled"; onToggled: root.layoutMode = checked ? "tiled" : "stacked" } }
                                RowLayout { Layout.fillWidth: true; Label { id: notice; text: "排版选项会应用到 PDF 输出。"; color: root.secondaryTextColor; Layout.fillWidth: true; wrapMode: Text.WordWrap }
Button { text: converter.running ? "转换中…" : "开始转换"; highlighted: true; enabled: !converter.running && root.inputPath.length > 0 && root.outputPath.length > 0; onClicked: converter.convert(root.inputPath, root.outputPath, root.sourceFormat, root.targetFormat, root.pageSize, root.fontSize, root.margin, root.layoutMode) } }
                            }
                        }
                    }
                }
            }
        }
    }
}

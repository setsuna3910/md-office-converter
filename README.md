# 文档转换器

基于 Qt 6 / QML 的本地桌面 GUI，支持 Markdown、Word（docx）和 PDF 的转换入口。

## 构建

```bash
qmake6 md-office-converter.pro
make -j$(nproc)
./md-office-converter
```

需要 `pandoc`。Markdown → PDF 需要 `xelatex`，PDF → Markdown 需要 `pdftotext`（Poppler）。

## Windows

安装 Qt 6 Desktop、CMake、Ninja 或 Visual Studio，以及 pandoc。然后在 Qt 终端中运行：

```powershell
qt-cmake -S . -B build
cmake --build build --config Release
.\build\Release\md-office-converter.exe
```

程序使用 Qt Quick Controls Material，支持浅色和深色主题切换。拖拽文件到导入区域即可开始设置转换。

PDF 转 Markdown 支持内置 Poppler。发布 Windows 版本时，将 `pdftotext.exe` 及其依赖文件放到程序旁边的 `tools` 文件夹，程序会优先使用系统工具，找不到时自动使用内置工具。

也可以使用 CMake：

```bash
qt-cmake -S . -B build
cmake --build build -j$(nproc)
./build/md-office-converter
```

## Linux AppImage

先安装 `linuxdeploy`、`appimagetool` 和 Qt 的 linuxdeploy 插件，然后运行：

```bash
packaging/linux/build-appimage.sh
```

脚本会把 Qt Quick、Material Controls 和 `tools/pdftotext` 一起放进 AppImage。

## Windows portable exe

在 Qt 6 Desktop Developer PowerShell 中运行：

```powershell
qt-cmake -S . -B build -G Ninja
cmake --build build --config Release
.\packaging\windows\build-portable.ps1
```

脚本会调用 `windeployqt`，部署 Qt Quick、QML、Quick Controls Material 和平台插件。Windows 版本的 `tools\pdftotext.exe` 需要使用 Windows 编译的 Poppler 二进制，不能使用 Linux 版本。

如果 Poppler 文件位于 `C:\tools\poppler\bin`，可以这样打包：

```powershell
.\packaging\windows\build-portable.ps1 -PopplerBin C:\tools\poppler\bin
```

脚本会复制 `pdftotext.exe` 以及同目录下的 DLL，避免运行时缺少 Poppler 依赖。

如果需要一个完整的 Windows 安装程序，在安装 NSIS 后运行：

```powershell
qt-cmake -S . -B build -G Ninja
cmake --build build --config Release
cpack --config build/CPackConfig.cmake -G NSIS
```

最终会生成一个 `文档转换器-0.1.0-win64.exe` 安装包，安装包内包含程序和 Qt 运行库。单个 exe 内部仍然需要携带这些运行库，因此使用 NSIS 安装包比裸 exe 更可靠。

## GitHub Actions 自动生成 Windows 包

将项目上传到 GitHub 后，推送一个版本标签：

```bash
git add .
git commit -m "build windows package"
git push origin main
git tag v0.1.0
git push origin v0.1.0
```

GitHub Actions 会在 Windows 2022 runner 上安装 Qt、编译项目、运行 `windeployqt`，并生成 `md-office-converter-windows.zip`。也可以在 GitHub 的 Actions 页面手动运行 `Windows Build`。

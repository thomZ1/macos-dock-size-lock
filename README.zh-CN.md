<img src="docs/icon.png" width="96" align="right" alt="DockLock 图标">

# DockLock · 锁定 Mac 程序坞大小

拖动 Dock 分隔线时容易误改图标大小？先调好大小，再用 DockLock 锁定。以后想调整，重新打开就能解锁。

[下载 v1.0.0 通用版](https://github.com/thomZ1/macos-dock-size-lock/releases/download/v1.0.0/DockLock-1.0.0-universal.zip) · [SHA-256 校验文件](https://github.com/thomZ1/macos-dock-size-lock/releases/download/v1.0.0/SHA256SUMS) · [English](README.md)

同一个安装包包含 Apple 芯片和 Intel 版本，最低编译目标为 macOS 12。使用 Swift 和 AppKit 编写。

## 使用方法

1. 拖动程序坞分隔线，调到喜欢的图标大小。
2. 打开 DockLock，选择「锁定当前大小」。程序坞会短暂消失并自动恢复。
3. 需要调整时，再次打开 DockLock，选择「解锁大小」。调整后可以重新锁定。

点「取消」会直接退出。锁定后，系统设置里的大小滑块也会受到限制。添加、移除和排序图标仍然可用。鼠标悬停放大是独立设置，因此图标仍可能在悬停时变大。

## 安装与校验

将上面的 ZIP 和 SHA256SUMS 下载到同一个文件夹，在终端进入该文件夹，运行

```sh
shasum -a 256 -c SHA256SUMS
```

确认结果显示 `DockLock-1.0.0-universal.zip: OK`，再解压并将 DockLock 拖到「应用程序」。

**签名说明**　下载版使用本地临时签名，未经 Apple 公证。macOS 可能阻止打开。也可以先查看 [Swift 源码](main.swift)，再按下方步骤自行编译。

## 系统改动与卸载

DockLock 写入当前用户的 `com.apple.dock` 偏好项 `size-immutable`，回读确认后重启当前用户的程序坞。它保留原来的图标大小数值，退出后锁定依然有效。程序没有开机启动项、后台服务、数据统计或网络请求。受管理的 Mac 可能限制此设置。

卸载前先解锁，再把应用移到废纸篓。如果已经删除应用但程序坞仍被锁定，可以在终端运行以下命令解锁并重启程序坞。

```sh
defaults write com.apple.dock size-immutable -bool false
killall -u "$(id -un)" Dock
```

## 从源码构建

安装 Xcode 命令行工具后，在仓库根目录运行

```sh
./build.sh
.build/DockLock.app/Contents/MacOS/DockLock --test
.build/DockLock.app/Contents/MacOS/DockLock --check-ui
open .build/DockLock.app
```

第一项测试在独立的临时偏好域中写入配置，对真实锁定状态只读。界面测试会依次显示两种窗口并自动取消。两项测试都不会重启程序坞。最后一行打开应用，供手动使用。

运行 `./package.sh` 可构建通用版本、验证签名，并在 `dist/` 生成 ZIP 和校验文件。实测范围见[发布说明](https://github.com/thomZ1/macos-dock-size-lock/releases/tag/v1.0.0)。

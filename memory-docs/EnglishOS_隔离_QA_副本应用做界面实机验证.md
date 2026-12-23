---
name: EnglishOS 隔离 QA 副本应用做界面实机验证
description: 验证 EnglishOS 界面改动但不碰真实数据;复现首次启动与系统授权弹窗流程;为沙盒应用另建隔离容器做冒烟
metadata:
  type: project
  category: project_engineering_configuration
  source: auto
  keywords: 隔离 QA 副本, 独立沙盒容器, plutil 改 bundle id, ad-hoc 重签名, 界面冒烟验证
---

EnglishOS 做界面级实机验证时可用隔离 QA 副本避免触碰真实个人库：从 DerivedData/Build/Products/Release/EnglishOS.app 用 ditto 复制出一份 app，再用 plutil -replace CFBundleIdentifier 改成如 com.xuexin.EnglishOS.wordbookqa 的独立标识（可同时改 CFBundleDisplayName 便于区分），然后 codesign --force --deep --sign - 并带上 App/EnglishOS.entitlements 重新 ad-hoc 签名，校验通过后 open -n 启动。由于 bundle id 不同，macOS 会为其新建独立沙盒容器，全部读写落在 ~/Library/Containers/<副本标识> 下，正式容器与 english_user.db 不受影响，可据此逐屏走查导入预览、系统文件面板 ⌘⇧G 路径跳转等流程。收尾删除副本 app 与临时 derivedData 目录；注意 ~/Library/Containers/<副本标识> 内的 containermanagerd 元数据文件用终端 rm 会报 Operation not permitted，属系统保护，留下空目录不影响正式环境。ad-hoc 每次重签会改变代码身份，钥匙串条目会重新要求授权，验证时用测试专用账户名以免弹窗阻塞测试。

## 来源
- EnglishOS 记单词词书模块与词表导入开发

## 2026-12-23 复测补充：当前系统手动 ad-hoc 签名受阻，构建期覆盖 bundle id 可行

在 macOS 27.2.1（26B131）上，从 `CODE_SIGNING_ALLOWED=NO` 的 arm64 Release 构建复制独立 bundle id 副本后，尝试 `codesign --force [--deep] --sign -`（保留沙盒 entitlements）和去掉沙盒改用 `ENGLISHOS_DATA_ROOT` 临时目录两种方式，进程都停在 `_dyld_start`、内存约 112K 后退出，不出现窗口或可访问性树。统一日志中 `amfid` 报：`Code=-423 "The file is adhoc signed or signed by an unknown certificate chain"`。本机 `security find-identity -v -p codesigning` 为 0 个有效身份。结论：此环境不能再用手动复制 app 后 ad-hoc 重签启动隔离 QA 图形副本；未绕过系统安全限制。

同日改用构建期覆盖 bundle id 路径并成功：`xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Debug -derivedDataPath /tmp/eos-notes-qa-derived -destination 'platform=macOS,arch=arm64' ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates PRODUCT_BUNDLE_IDENTIFIER=com.xuexin.EnglishOS.notesqa26 build`。Xcode 产出的本地签名 Debug 应用可正常启动，沙盒自动隔离到 `~/Library/Containers/<唯一 bundle id>/Data/Library/Application Support/EnglishOS/database/english_user.db`，无需 `ENGLISHOS_DATA_ROOT`，仅按该 bundle id 连接，避免误连正式应用。已用该副本完成统一学习笔记界面走查，随后按 pid 退出 QA 进程，删除派生目录、临时日志与容器内数据；容器仅余系统保护的 `.com.apple.containermanagerd.metadata.plist` 与空目录（终端删报 Operation not permitted）。未触碰正式应用、真实学习库或钥匙串凭据。

走查工具注意：当前 macOS 的系统 `.confirmationDialog` 在 CUA 中报 `Accessibility is unavailable for the target window`，窗口截图纯白且按键无法确认/取消，应用内自定义确认卡片可正常读取与操作；不要用 `qaApp.paste`（曾误粘系统旧剪贴板），优先 `setValue` 或已聚焦输入框 `typeText`；不要用 `qaCua.getApp("EnglishOS")` 按显示名定位窗口（会误拉起已安装正式应用），应使用唯一 bundle id 连接 QA 实例。

## 2026-12-23 正式版发布核对补充

本机正式版 2.0.0（3）使用 `xcodebuild` Release 默认本地签名（`CODE_SIGN_IDENTITY=-`，arm64，ad-hoc + hardened runtime）构建，不覆盖 bundle id；`codesign --verify --deep --strict --verbose=2` 为 valid，entitlements 确认含 `app-sandbox`、`network.client`、`files.user-selected.read-write`、`device.audio-input` 且无 `get-task-allow`。替换前备份旧 `EnglishOS.app`、整份容器 Application Support 与旧 zip 至 `~/Library/Application Support/EnglishOS-2.0.0-b2-rollback.L5UJsi/`，并用 sqlite 备份 API 生成 `before.sqlite` 快照；替换启动后用只读查询核对真实库 `integrity_check=ok`、学习记录与词书逐行一致，再核对预览包代次和今日计划 revision 的正常升级。正式构建、安装包 zip 与备份均在仓库外或被 .gitignore 忽略，不纳入提交。

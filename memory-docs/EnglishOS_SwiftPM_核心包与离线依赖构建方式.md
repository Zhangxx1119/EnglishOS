---
name: EnglishOS SwiftPM 核心包与离线依赖构建方式
description: 构建或测试 EnglishOS 核心逻辑与工程环境;在 EnglishOS 应用内新增功能模块并内置内容包;打包 EnglishOS 分发压缩包给他人安装
metadata:
  type: project
  category: project_engineering_configuration
  source: auto
  keywords: SwiftPM 核心包, 手写工程文件, 内置 GRDB 依赖, xcodebuild Release 产物, iconutil 图标生成
---

EnglishOS（/Users/xuexin/Documents/study/project/EnglishOS）沿用同机 personal-planner 工程的构建形态：仓库根的 SwiftPM 核心包定义 EnglishOSCore 库与 EnglishOSCoreTests 单元测试目标，App 目录放 SwiftUI 源码；工程侧采用手写工程文件方案，project.pbxproj 仅数十行并通过本地包引用指向仓库根，避免 Xcode 另建一套源码声明，共享 scheme 置于 xcshareddata/xcschemes。第三方依赖走内置 GRDB 依赖路线：把 personal-planner 的 Vendor/GRDB.swift 连同版本记录文件整体复制进本工程 Vendor 目录，无需联网解析包；GRDB 自身在 Swift 6 下产生大量 Sendable 警告，属依赖噪音不应据此判定新代码有问题。核心验证命令为 `swift build --package-path . -j 6` 与 `swift test --package-path . -j 6`（用例数随功能增长，2026-12-19 实测 40 项约 12–15 秒全绿）；跑测试前需 export ENGLISHOS_PACK_DIR 指向扩展课包目录，否则真实扩展包集成用例会被静默跳过，全绿并不代表课包链路已验证。全量编译耗时数分钟，宜用后台构建日志方式执行并写入临时日志，再用 grep 过滤 error: 与 Build complete 或 Executed 读取结果。应用层产物用 xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release -derivedDataPath DerivedData -destination 'platform=macOS,arch=arm64' ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates build，同样重定向日志后过滤 error: 与 BUILD 判定成败，产物落在 DerivedData/Build/Products/Release/EnglishOS.app；只想验改动不想覆盖既有产物时，把 derivedDataPath 换成 mktemp 出的临时目录。改动单个视图文件时可先用 swiftc -frontend -parse 做不依赖整工程的语法自检。应用图标不依赖 Assets.xcassets：用 swift Tools/make_icon.swift 生成 iconset，再由 iconutil -c icns 产出 App/Resources/AppIcon.icns 并在 Info.plist 写 CFBundleIconFile；演示内容包由 python3 Tools/build_b02_demo_pack.py 生成到 Tools/out，该目录已在 .gitignore 中排除。分发压缩包产出用 `ditto -c -k --sequesterRsrc --keepParent DerivedData/Build/Products/Release/EnglishOS.app build/EnglishOS-1.0.0.zip`，整包约 9 MB，build/ 目录本身被 .gitignore 排除。

## 来源
- EnglishOS 离线英语学习应用核心工程搭建与内容包生成
- EnglishOS 代码纳入 Git 并推送 GitHub 与 Gitee 双远端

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

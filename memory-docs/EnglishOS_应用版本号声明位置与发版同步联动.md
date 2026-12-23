---
name: EnglishOS 应用版本号声明位置与发版同步联动
description: 为 EnglishOS 发布新版本并改版本号;排查课包安装被判定客户端过旧;核对备份清单记录的客户端版本
metadata:
  type: project
  category: project_engineering_configuration
  source: auto
  keywords: clientVersion 闸门, 版本号同步, BackupManifest 版本, 发版核对
---

EnglishOS 应用版本号没有单一来源，发版需同步四处，否则产物显示旧版本或课包被判客户端过旧：
1) App/Info.plist 的 CFBundleShortVersionString 与 CFBundleVersion，决定构建产物与安装包版本；
2) Sources/EnglishOSCore/PackManager.swift 的常量 clientVersion：与课包 manifest 的 minClientVersion 比较，过低抛 clientTooOld，是课包兼容闸门而非纯展示值；
3) Sources/EnglishOSCore/BackupService.swift 的 BackupManifest.appVersion，自 2.0.0 起引用 PackManager.clientVersion，不再硬编码字面量；
4) README.md 顶部当前版本行。
2026-12-24 发布 2.1.0 (4) 时同步为 Info.plist 2.1.0 / 4 与 PackManager.clientVersion="2.1.0"。xcodebuild 构建期默认签名 Release 产物实测 Info.plist 为 2.1.0 / 4、bundle id com.xuexin.EnglishOS，codesign --verify --deep --strict 退出码 0，Signature=adhoc、flags=0x10002(adhoc,runtime)，entitlements 恰为沙盒/音频输入/用户选文件读写/网络客户端 4 项且无 get-task-allow；ditto 替换正式版（未手工 codesign 重签）后启动正常，真实库升至 schema 6 且 integrity_check=ok。

## 来源
- EnglishOS 2.0 启动审计与知识地图及 v5 迁移预览课包构建

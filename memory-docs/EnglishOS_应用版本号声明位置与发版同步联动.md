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
2026-12-24 同日 SL-7 发布 2.1.0 (5) 时，只把 Info.plist 的 CFBundleVersion 从 4 改为 5（README.md 顶部当前版本行改为「2.1.0（5）」），CFBundleShortVersionString 保持 2.1.0、PackManager.clientVersion 保持 "2.1.0"（课包 minClientVersion 兼容闸门未变，无需升 clientVersion）、contentVersion 保持 2.1.0-stage.2、个人库 schema 保持 6。签名 Release 实测 2.1.0 / 5、ad-hoc + runtime、entitlements 恰 4 项，ditto 替换（未手工重签）后新进程正常启动，真实库 43 张表行数与替换前基线零差异；zip 用 ditto -c -k --sequesterRsrc --keepParent 生成后建议再做临时解压 codesign --verify 核对（验签完删临时目录不运行）。双远端普通推送命令分别为 git push origin main 与 git push gitee main:master（注意不是 gitee/main:master）。

## 来源
- EnglishOS 2.0 启动审计与知识地图及 v5 迁移预览课包构建

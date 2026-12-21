---
name: EnglishOS 应用定位与 eospack 内容包形态
description: 继续开发 EnglishOS 内容包与题库结构;调整课程课时题目的数据字段与标识约定;排查 EnglishOS 内容包安装启动警告
metadata:
  type: project
  category: project_introduction
  source: auto
  keywords: eospack 内容包, PackManager 安装校验
---

EnglishOS（工程 /Users/xuexin/Documents/study/project/EnglishOS）是 macOS 原生离线英语学习应用，核心能力随内容下发：题库评测、间隔复习调度、学习报告、备份与 AI 服务，题目自带正确项、中文讲解与选项反馈。其内容以 eospack 内容包分发，本质是 zip 归档：根目录含内容包文件清单（JSON，声明每个资源的相对路径与字节数）与结构化内容数据（课程、课时、知识点、词库、句库、例句、题库、媒体、答案变体等集合），音频按相对路径存放在包内目录。内容包由工程 Tools 下的 Python 脚本离线构建，并作为内置启动包随应用发布；应用侧由 PackManager 承担安装校验与激活，启动时检查引用一致性并把问题汇总成启动警告列表。关键约定：例句引用的句子标识必须与题库标识命名规则一致，否则包安装即产生警告，且媒体清单声明的字节数应与实际文件一致。

---
name: EnglishOS 沙盒容器数据目录与本地库核验点
description: 核验 EnglishOS 落库的学习记录与复习任务;排查 EnglishOS 全新首启与数据残留;定位 EnglishOS 已激活课包内容库路径
metadata:
  type: project
  category: project_environment_configuration
  source: auto
  keywords: ""
---

EnglishOS（bundle id com.xuexin.EnglishOS）在 App Sandbox 下运行，全部运行时数据位于容器 ~/Library/Containers/com.xuexin.EnglishOS/Data/Library/Application Support/EnglishOS：database/english_user.db 是个人学习用户库，packs/<主题包>-g<代次>/english_content.db 是每个已激活课包的内容库快照（如 B01-g1-1），staging/ 为导入资源包的暂存目录。用户库可用系统 sqlite3 直接核验：pack_activation 含 pack_id、pack_version、generation、status；learning_record 含 question_id、ability、classification、first_classification、formal、local_day、help_json；record_revision 按 attempt_id 记录每次改写的 revision_no 与分类；knowledge_mastery 含 target_id、ability、level、interval_days 与各分类计数；review_task 含 target_kind（word 或 intent）、target_id、ability、due_day、interval_days、origin（auto 或 manual）、state；favorite 含 kind、ref_id、title。内容库同样可用 sqlite3 统计 course、question、word、media_resource 行数确认包内容完整。要复现全新首启，先删除该容器目录再启动应用；应用产物在 DerivedData/Build/Products/Release/EnglishOS.app，用 open 启动后数据才会写进容器。

## 来源
- EnglishOS 离线英语学习应用核心工程搭建与内容包生成

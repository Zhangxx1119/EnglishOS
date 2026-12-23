---
name: EnglishOS 个人学习库迁移版本链与三处联动约定
description: 为 EnglishOS 学习库新增迁移时使用;排查迁移版本断言与备份恢复异常时使用
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 数据库迁移链, schema 版本, 迁移断言联动
---

EnglishOS 个人学习库 english_user.db 由 UserDatabase.swift 的 currentSchemaVersion 与 GRDB DatabaseMigrator 管理，当前 currentSchemaVersion=6。迁移链依次为 v1_initial、v2_wordbook、v3_vocabulary、v4_week1_and_attempt_drafts、v5_eos2_plan_and_evidence（2.0 五表）与 v6_stage_learning（2.1.0 新增 stage_profile、stage_gate_state、stage_section_progress、stage_attempt、stage_check_session 共 5 张 stage_* 表与 7 个索引）。新增迁移必须三处联动：一、UserDatabase 追加迁移并递增 currentSchemaVersion；二、BackupService.userTablesInRestoreOrder 末尾加入新表（v6 五表已核对），否则备份恢复与清空漏表；三、VocabularyMigrationTests 与 CoreTests 的 schemaVersion 断言及 grdb_migrations 清单同步更新。只改源码不改断言会让测试失败；只改断言不补表清单会让恢复丢数据。
2026-12-24 发布 2.1.0 (4) 实测：全量 swift test 171 项 0 失败 0 跳过；真实库替换正式版启动后 v5 升 v6 成功，只读核对 integrity_check=ok、app_meta schema_version='6'、grdb_migrations 6 条、业务表 43 张，原 38 张表中除 grdb_migrations 与跨日自动新建当日 eos2_plan/eos2_step 外其余 35 张行数不变，user_word=74、vocabulary_plan_item=60、packs 15 目录一致。

## 来源
- EnglishOS 2.0 预览课包生成器与学习库 v5 迁移构建
- EnglishOS 2.0 启动审计与知识地图及 v5 迁移预览课包构建

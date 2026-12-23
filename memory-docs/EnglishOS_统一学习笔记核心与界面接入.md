---
name: EnglishOS 统一学习笔记核心与界面接入
description: 实现或修改 EnglishOS 学习笔记功能时;排查 EnglishOS 笔记旧数据兼容问题时
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: NoteService, 学习中心, NoteKind, 统一笔记, 阶段学习笔记
---

EnglishOS 统一学习笔记复用 note 表，schema 6 下不新增笔记迁移，备份恢复沿用 BackupService 的 note 表。NoteService 的 NoteKind 扩为 6 类：word、word_meaning、v2_lesson、v2_step、v2_expression，以及 v2.1.0 新增 stageSection = "v2_stage_section"（显示名「阶段学习」，ref_id 为小节 section.id）。核心规则不变：逻辑唯一键 (ref_kind, ref_id)；换行规范化并 trim、保留内部换行；上限 2000 个 Swift Character；空白保存等同删除；更新保留 created_at 并清理同目标重复行；读取按 updated_at 降序去重并跳过空白；未知旧类型保留并只读显示为其他。笔记只写 note 表，不联网、不调 AI、不写 learning_record、knowledge_mastery、eos2_* 或 review_task。LearningService 与 VocabularyService 原笔记 API 保留并委托 NoteService。
App 层 V2Notes.swift 提供编辑弹窗 V2NoteEditorSheet 与应用内删除确认卡（macOS 系统 confirmationDialog 在 CUA 中不可访问故不用），V2NoteFilter.stage 支持类型筛选；StageSectionView 与 StageGateDetailView 有记笔记入口；学习中心 V2CenterView 支持搜索/筛选并提供「回到原小节」按钮（v2.notes.backToStageSection 调用 store.openStageSection(sectionID:)）跳回对应小节讲义页。2026-12-24 验证：NoteTests 与全量 swift test 171 项 0 失败 0 跳过通过；真实库升级后只读核对 note=0，随本机正式版 2.1.0 (4) 发布。

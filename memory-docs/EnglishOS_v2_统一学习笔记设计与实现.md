---
name: EnglishOS v2 统一学习笔记设计与实现
description: EnglishOS 2.0（3）统一笔记能力：NoteService 复用 note 表、五类目标与规范化规则、旧数据兼容、页面入口、学习中心管理、隔离 QA 走查、正式版发布核对与剩余未覆盖边界
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 统一笔记, NoteService, note 表, 学习中心笔记, V2NoteEditorSheet, 笔记规范化
---

# EnglishOS v2 统一学习笔记

## 定位与数据边界

EnglishOS 2.0 新增统一学习笔记能力，设计文档位于 `Docs/v2.0.0/Overview/Notes-Design.md`。笔记只保存在本机，复用 v1 创建的 `note(id, ref_kind, ref_id, body, created_at, updated_at)`，不新增表/列或迁移，`UserDatabase.currentSchemaVersion` 保持 5；`BackupService` 既有 `note` 表清单覆盖导出、恢复与清空。笔记不调用 AI、不联网，不写 `learning_record`、`knowledge_mastery`、`eos2_*` 或 `review_task`，不影响成绩、掌握度与复习。不包含语音、图片、云同步、分享，AI 教师不读取笔记。

## 五类目标与统一规则

`NoteKind`（`Sources/EnglishOSCore/NoteService.swift`）定义：`word`（经典词典用户词条，`ref_id` 为 `uw.` 开头 `wordId`）、`word_meaning`（离线词库/经典词典/经典单词词义 `meaningId`）、`v2_lesson`（课程 `lessonID`）、`v2_step`（步骤 `stepKey`）、`v2_expression`（今日表达 `lessonID`）。

- 逻辑唯一键 `(ref_kind, ref_id)`；读取/列表按 `updated_at DESC, id DESC`，跳过规范化后为空的旧行并去重。
- 保存前将 `\r\n`/`\r` 规范为 `\n`，trim 首尾空白，保留内部换行；`NoteService.maxBodyLength = 2000`（Swift `Character` 计数），超长抛 `NoteServiceError.bodyTooLong(max:)` 且不覆盖原笔记；空白正文等同删除并返回 `nil`。
- 更新保留最新行 `created_at`，只改 `body/updated_at`，并删除同目标其余重复行；删除幂等；空/纯空白目标抛 `NoteServiceError.invalidTarget`；搜索对正文、`refID`、类型标题与 raw kind 大小写不敏感，空查询返回全部。
- 旧 `LearningService.noteBody/saveNote` 与 `VocabularyService.noteBody/saveNote/noteRows` 原签名保留，内部委托 `NoteService`；未知旧 `ref_kind`（如 `custom_legacy`）不丢弃，学习中心以“其他”只读展示。

## App 层结构与入口

`EnglishOSEngine` 公开 `notes: NoteService`。`App/V2Notes.swift` 定义 `V2NoteTarget`、`V2NoteItem`、`V2NoteFilter`、`AppStore` 笔记刷新/目标解析/保存删除动作、`V2NoteInlineSummary`、`V2NoteEditorSheet`（2,000 字限制、字数提示、错误保留弹窗）与应用内删除确认卡片 `V2NoteDeleteConfirmCard`；`App/Theme.swift` 提供 `DangerButtonStyle`。当前 macOS 系统 `.confirmationDialog` 在走查工具中不可访问，因此编辑弹窗与学习中心删除共用应用内确认卡片（学习中心以半透明遮罩叠放卡片）。

`AppStore` 新增 `v2Notes`、`v2NoteEditor`、`v2NoteSearch`、`v2NoteFilter`，在 2.0 加载完成、进入今日/课程/单元/步骤/练习、学习中心刷新与数据变更重置时维护；`RootView` 挂载编辑 sheet。入口：今日表达卡、课程详情头部、2.0 步骤页工具栏（仅 `session.content != nil`，题卡上方有笔记时显示摘要）；2.0 离线词库保留自动保存，增加字数统计、2,000 字拦截与错误提示、空白清除、离页刷新；学习中心「笔记」支持搜索、类型筛选（全部/词义/课程/步骤/今日表达）、类型徽标、解析标题/副标题/正文/更新时间、编辑、应用内删除确认、无笔记与筛选无结果空态，收藏计数使用统一 `v2Notes.count`。经典词典与经典单词模块保留原 UI，保存改走统一动作并正确处理超长/错误/清除提示；经典生词本「我的笔记」显示计数并通过「查看词卡」进入经典词卡的统一义项笔记输入区。

## 验证与未验证

- 核心：`Tests/EnglishOSCoreTests/NoteTests.swift` 8 项通过（2026-12-23 复跑 `swift test --package-path . --filter NoteTests` 为 8/8、0 失败、1.667 秒）；全量 `swift test --package-path .` 执行 133 项、0 失败（发布前该轮 4 项外部词包目录依赖跳过；最终发布复验补齐目录后 0 跳过、176.052 秒）；`build_v2_preview_pack.py --check`、`migration-test.py`、`prototype-test.cjs` 通过；该轮未签名 arm64 Release 构建成功。
- 隔离界面走查（2026-12-23 通过）：用 `xcodebuild` Debug 覆盖 `PRODUCT_BUNDLE_IDENTIFIER=com.xuexin.EnglishOS.notesqa26` 构建唯一 bundle id 的沙盒 QA 副本并走查：今日表达/课程详情/步骤页保存、行内摘要、编辑回填与删除；2.0 离线词库 `confirm`/`payment` 自动保存回填、2,001 字超限拦截且原内容与库不变、清空回删；学习中心重启保留笔记、搜索“付款”命中与无结果空态、类型筛选“步骤”、编辑步骤笔记、自定义删除卡片取消/确认与计数刷新；向隔离库插入 `custom_legacy` 旧类型笔记，学习中心只读显示“其他”且无编辑删除按钮；经典词典 `word_meaning m.check.1` 保存与清空回删；经典生词本显示“我的笔记（1）payment · 付款”，查看词卡回填、追加保存并更新 `m.v0180.1`、清空保存后行删除且计数归零。
- 走查发现与修复：系统 `.confirmationDialog` 在当前 macOS 的 QA 工具中报 `Accessibility is unavailable for the target window`、窗口纯白且按键无效；已替换为 `V2NoteDeleteConfirmCard` 与 `DangerButtonStyle`，重建 Debug QA 副本后取消、确认删除与编辑弹窗内删除取消均复测通过。
- QA 边界与事件：只在唯一 QA 容器读写合成笔记，未触碰正式数据库与凭据；走查中一次 `qaApp.paste` 误粘系统旧剪贴板到隔离库临时笔记，已立即用 `setValue` 更正并核对 SQLite 与界面，后续改用 `setValue`/`typeText`；一次按显示名定位窗口误拉起已安装正式应用，立即退出且未在其中操作任何内容。收尾已退出 QA 进程并删除派生目录、临时日志与容器内数据（仅余系统保护的 containermanagerd 元数据空目录）。
- 未覆盖边界：VoiceOver；备份导出/恢复/清空界面操作（仅核心测试覆盖）；写入失败注入的界面展示；经典自定义 `word` 词条笔记 UI；真实库笔记写入与破坏性操作；Developer ID 签名公证或商店分发。本机 ad-hoc 正式版只做启动与只读核对，不等同完整验收。

## 正式版发布（2026-12-23）

- 本机正式版由 2.0.0（2）升至 2.0.0（3）并替换启动：`App/Info.plist` 的 `CFBundleShortVersionString=2.0.0`、`CFBundleVersion=3`；`PackManager.clientVersion` 保持 `2.0.0` 兼容课包/备份比较；schema 保持 5。arm64 Release 默认 ad-hoc + hardened runtime 构建成功，`codesign --verify --deep --strict` 通过，entitlements 含沙盒、联网、用户选择文件读写与麦克风，无 `get-task-allow`。`build/EnglishOS-2.0.0.zip` 与 `~/Downloads/EnglishOS-2.0.0.zip` 均 47,583,106 字节，SHA-256 `0547229949ae3d79c2963c6ea837f794439c43e1bb24e77823af5e3d4171c6de`，`unzip -tq` 无错误；均为忽略文件。
- 替换前备份旧应用、整份学习档案与旧安装包至 `~/Library/Application Support/EnglishOS-2.0.0-b2-rollback.L5UJsi/`（含 `before.sqlite` 快照）。启动正式版后真实库 `integrity_check=ok`，schema 迁移记录保持 5 条；`learning_record=3`、`user_word=74` 与备份逐行 diff 一致，`vocabulary_plan_item=60`、`note=0`、`favorite=0`、`review_task=0`、`eos2_resume=0` 保持；内置 `EOS2-PREVIEW` 由 0.1.0 第 1 代升为 0.2.0 第 2 代 active，`eos2_plan` 旧 `eos2.2026-12-23.r1` 归档并生成 `r2`（rules 升为 `eos2.plan/2`），属正常升级；新首页显示“记笔记”入口，设置页可达。该验证只读真实库，未在其中写笔记或执行破坏性操作。

## v2.1.0 阶段学习笔记接入（schema 6 / stageSection）

- `NoteKind` 由 5 类扩为 6 类：新增 `stageSection = "v2_stage_section"`，显示名「阶段学习」，`ref_id` 为阶段小节 `section.id`。复用既有 `note` 表，`UserDatabase.currentSchemaVersion` 升至 6 仅因阶段学习 5 张 `stage_*` 表迁移，笔记本身不新增表/列或迁移，备份恢复仍走 `BackupService` 的 `note` 表。
- 核心规范化规则不变：`(ref_kind, ref_id)` 逻辑唯一、换行规范化与 trim、2,000 字符上限、空白等同删除、保留 `created_at` 并清理重复行、未知旧 `ref_kind` 只读显示「其他」；笔记仍只写 `note` 表，不联网、不调 AI、不写 `learning_record` / `knowledge_mastery` / `eos2_*` / `review_task`。
- App 层：`V2NoteFilter.stage` 支持按「阶段学习」筛选；`StageSectionView`（小节讲义页）与 `StageGateDetailView`（关卡详情页）提供记笔记入口；学习中心 `V2CenterView` 支持搜索/筛选并提供「回到原小节」按钮（`v2.notes.backToStageSection`，调用 `store.openStageSection(sectionID:)`）跳回对应小节讲义页。删除仍使用应用内确认卡片而非系统 `confirmationDialog`。
- 验证与发布（2026-12-24）：`NoteTests` 与全量 `swift test` 171 项 0 失败 0 跳过通过；随本机正式版 `2.1.0 (4)` 发布，真实库 v5→v6 升级后只读核对 `note=0`，未在真实库写入笔记。

## 来源

EnglishOS 统一学习笔记设计与实现（2026-12-23）；v2.1.0 阶段学习笔记接入与 2.1.0 (4) 发布核对（2026-12-24）。

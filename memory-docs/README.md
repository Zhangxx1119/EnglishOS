# EnglishOS 记忆文档

本目录是 Qoder 项目记忆（`~/.qoder/projects/-Users-xuexin-Documents-study/memory/`）中 EnglishOS 相关记忆 MD 的本地可读副本。

**约定**：每次完成任务后，把本次任务对应的记忆 MD 新增或更新到本目录，并同步 Qoder 项目记忆中的对应文件；同时更新下方索引。

## 最近更新

- **2026-12-24**：完成阶段学习 SL-7 教材卫生收口并发布本机正式版 **2.1.0 (5)**（`CFBundleVersion` 4→5，`CFBundleShortVersionString=2.1.0`、`clientVersion="2.1.0"`、`contentVersion=2.1.0-stage.2`、schema 6 均不变）：清理 79 个内容源文件散文中的 `Gxx`/`Fxx`/`B0x` 代号、`audioId`/`audioScript`/`rubric` 字面字段名与 11 个 slug 括号，清除 G04 过时「缺包」误导、改写 5 道包归属元问题题（全库仅 3 题 `correctOptionIds` 变更）与贬损干扰项，修正学前预备范围；`validator.py` 与 2 项新 XCTest 双层防回归，`swift test` **173 项 0 失败 0 跳过**；「从这里开始」toast 按真实新增略过差集提示，窄栏品牌文字防折行。本轮 **Qoder MCP 全部断开**，未执行 CUA 界面走查、未用脚本绕过、未写云端记忆（仅更新本地既有 `source:auto` MD、`MEMORY.md` 与 `memory-docs/`）；`ditto` 未重签替换正式版（新回滚目录 `EnglishOS-2.1.0-b5-rollback.9SK7DR`，SL-6 `atkzL8` 保留），旧进程退出后静止库基线核对 43 张表行数**全部零变化**，zip 51,306,570 字节、SHA-256 `37d2fb48…`（解压验签通过）。
- **2026-12-24**：完成阶段学习 SL-6 改版并发布本机正式版 **2.1.0 (4)**（内容 `2.1.0-stage.2`、个人库 schema 6）：信息架构重排去代号铺屏、小节先讲后练并复用计划 `stepID`（SQL 守卫隔离 `teaching` 提交）、`RootView` 固定 `contentW` 与 1060 pt 限宽排版整改、Starter 300 词全量离线词卡（241 课包例句 + 59 标注内置教学例句）与五档词书零污染、深色切回跟随系统移除 `.preferredColorScheme` 修复；`swift test` 171 项 0 失败 0 跳过、4 构建 exit 0、`validate.py` PASS，双隔离 QA CUA 走查通过；`ditto` 未重签替换正式版并只读核对真实库（仅 3 项预期差异、35 表零变化、5 张 `stage_*` 表浏览后仍 0 行），zip 51,303,493 字节，SHA-256 `64bc9d53…`；回滚目录 `~/Library/Application Support/EnglishOS-2.1.0-rollback.atkzL8`；SL-A05/A12 与 SL-A16 部分人工子项如实标跳过。
- **2026-12-24**：同步更新 4 条项目记忆并落盘本目录：个人库迁移链升至 v6 三处联动与真实库升级实测、统一笔记扩为 6 类（新增 `stageSection`）与「回到原小节」、版本号四处同步（2.1.0 / 4 / `clientVersion="2.1.0"`）与签名实测、隔离 QA 构建期 bundle id 覆盖（禁拷贝后手工 codesign）与 CUA 铁律及 WAL 快照 `immutable=1` 核对法。
- **2026-12-23**：发布本机正式版 2.0.0（3）并推送 GitHub `main` 与 Gitee `master`：`App/Info.plist` 构建号 2→3、ad-hoc hardened runtime 签名与沙盒/联网/文件/麦克风权限校验通过；全量核心 133 项 0 失败 0 跳过；zip 47,583,106 字节，SHA-256 `05472299…`；替换前备份旧应用、整份学习档案与旧安装包至 `~/Library/Application Support/EnglishOS-2.0.0-b2-rollback.L5UJsi/`；正式版启动显示新首页与“记笔记”入口，真实库学习记录 3、词书 74 逐行一致，`note/favorite/review_task/eos2_resume` 保持，`EOS2-PREVIEW` 升 0.2.0 第 2 代，`eos2_plan` r1 归档、r2 active；未做 Developer ID 公证/商店发布，未在真实库做笔记写入或破坏性操作。
- **2026-12-23**：实现 v2 统一学习笔记：新增 `NoteService` 复用 `note` 表（schema 5），统一五种 `NoteKind`、规范化/2,000 字/空白删除/重复行清理/旧类型只读保留；接入今日表达、课程详情、2.0 步骤页、2.0 离线词库自动保存校验与学习中心搜索筛选编辑删除，经典词典/生词本词卡保存委托统一服务；`NoteTests` 8 项与全量 133 项（开发阶段 4 项环境跳过，发布复验 0 跳过）通过；用 `xcodebuild` Debug 覆盖 bundle id 构建唯一沙盒 QA 副本完成笔记界面走查，期间将不可访问的系统 `confirmationDialog` 替换为应用内确认卡片并复测通过；随后随 2.0.0（3）正式版发布。
- **2026-12-23**：课程教材继续完善：U01、U03–U08 补齐编辑预览，形成八课 120 步多课次预览包（0.2.0，清单 schema/2，内容版本不变）；完成多课次核心/界面接入、125 项核心测试 0 失败、清单/迁移/原型校验与未签名 Release 编译；隔离 QA 副本启动停在 dyld_start，多课次界面走查未完成；随后随 2.0.0（3）正式版发布并装载为第 2 代。
- **2026-12-22**：校正 EnglishOS 2.0 步骤回执的事务、旧回执补链、预览自评与正式异议口径，并同步对应项目记忆。
- **2026-12-22**：完成 v1.2.3 5,000 词离线词库接入（VOCAB-CORE 1.2.3 + VOCAB-PLUS 1.2.3 + 完整清单；累计计划/七领域/离线检索/详情合并/未安装与可练区分；86 项核心测试、Release 与隔离 UI 抽查通过；未推送/未发布/未改真实库）。
- **2026-12-22**：完成 v1.2.2 R1–R4 修复（24 条 D7 夹具、口语证据分离、原文暴露持久化、提交与进度同事务）、VOCAB-CORE 1.2.2 首周 17 词同步、音频覆盖 35/60→60/60 补装、隔离 Release UI/权限复测；81 项测试全绿。
- **2026-12-21**：完成 v1.2.1 P0 A1–A5 修复与首周 60 词/D1–D7/离线库接入（schema v4、WEEK1 1.2.1、70 项 XCTest、Release 构建）；解锁后完成隔离 Release 主要 UI 走查并修复草稿“继续听辨”文案。
- **2026-12-21**：归档 v1.2.0 完成与未完成说明并整理整体推送范围（GitHub + Gitee）。
- **2026-12-21**：实现 v1.2.0 单词模块（格式 2 词典包、5,000 候选目录、v3 词汇表迁移、摸底/计划/卡片/成长/AI 教师界面与 57 项测试）。
- **2026-12-19**：9 个 1.1.0 课包（B01 修订 + B02–B08 + B15）全量导入正式应用，内容达到当前可用的「完全体」。
- **2026-12-19**：整理并导入「职场英语 74 词」个人词表到正式应用。
- **2026-12-19**：新增「记单词与我的词书」模块记忆；记录完成后同步记忆 MD 到本目录的约定。

## 文档索引

| 文档 | 内容 |
|---|---|
| [EnglishOS v2.1 阶段学习先讲后练改版与离线词卡](EnglishOS_v2_1_阶段学习先讲后练改版与离线词卡.md) | 2.1.0 (5) 教材散文卫生与 G04 误导题收口、防回归校验、起点略过差集提示；2.1.0 (4) 先讲后练/离线词卡/外观修复历史；无 MCP/CUA 边界与正式版替换只读核对 |
| [EnglishOS 个人学习库迁移版本链与三处联动约定](EnglishOS_个人学习库迁移版本链与三处联动约定.md) | schema 6 迁移链（v6 五张 stage_* 表）、UserDatabase / BackupService / 测试断言三处联动与真实库 v5→v6 核对 |
| [EnglishOS 应用版本号声明位置与发版同步联动](EnglishOS_应用版本号声明位置与发版同步联动.md) | Info.plist、PackManager.clientVersion、BackupManifest 引用与 README 同步规则；2.1.0 (4)→(5) 仅升构建号时 clientVersion 不变及签名实测 |
| [EnglishOS 统一学习笔记核心与界面接入](EnglishOS_统一学习笔记核心与界面接入.md) | NoteService 核心规则、6 类 NoteKind（含 stageSection）、应用内删除卡、阶段小节入口与「回到原小节」 |
| [EnglishOS v2 统一学习笔记设计与实现](EnglishOS_v2_统一学习笔记设计与实现.md) | NoteService 复用 note 表、六类目标（v2.1.0 起含 stageSection）与规范规则、旧数据兼容、页面入口、学习中心管理、隔离 QA 走查、2.0.0（3）与 2.1.0（4）发布核对 |
| [EnglishOS v2 八课多课次编辑预览教材与课次切换](EnglishOS_v2_八课多课次编辑预览教材与课次切换.md) | 八单元 120 步、schema/2、课包 0.2.0、课次切换与偏好、排课隔离、验证、正式版装载与未走查边界 |
| [EnglishOS v2 预览课包的预算档位、静默替代与换题曝光组约束](EnglishOS_v2_预览课包的预算档位、静默替代与换题曝光组约束.md) | 四档预算、静默替代、换题曝光组、来源去重与 eos2.plan/2 复用条件 |
| [EnglishOS 原生步骤：作答事务、正式成绩与断点](EnglishOS_原生步骤_作答事务_正式成绩_断点口径.md) | 统一回执、同事务投影、预览与自评分流、异议重算、曝光及草稿续接 |
| [EnglishOS v1.2.3 5,000 词离线词库接入与验收](EnglishOS_v1.2.3_5000词离线词库接入与验收.md) | 资源同步/哈希、5000 词与 5002 义项、累计计划/七领域/检索、测试/性能/隔离 UI、未测边界 |
| [EnglishOS v1.2.2 首周质量修复与词典离线补包](EnglishOS_v1.2.2_首周质量修复与词典离线补包.md) | R1–R4、VOCAB-CORE 1.2.2、音频覆盖与补装、隔离 UI/权限实测、剩余边界 |
| [EnglishOS v1.2.1 首周教材与离线词库实现状态](EnglishOS_v1.2.1_首周教材与离线词库实现状态.md) | P0 A1–A5、Week1 1.2.1 包/音频、D1–D7 核心、v4 迁移、共享预算、测试与阻塞边界 |
| [EnglishOS v1.2.0 完成说明归档与整体推送范围](EnglishOS_v1.2.0_完成说明归档与整体推送范围.md) | Completion 文档目录、已完成与未完成项、推送范围与本地排除项 |
| [EnglishOS v1.2.0 单词模块实现与本地验证状态](EnglishOS_v1.2.0_单词模块实现与本地验证状态.md) | v3 词汇表迁移、格式 2 词典包、VocabularyService、292 新词与合成音频、57 项测试与未完成项 |
| [1.1.0 九个课包全量导入与完全体内容状态](EnglishOS_1.1.0_九个课包全量导入与完全体内容状态.md) | B01 1.1.0 第 2 代 + B02–B08/B15 第 1 代；9 主题 63 课时 313 题 208 词 701 音频；剩余 19 主题占位 |
| [职场英语 74 词个人词表与真实导入](EnglishOS_职场英语_74_词个人词表与真实导入.md) | 用户背景与水平、74 词四主题词表、真实用户库备份与导入结果 |
| [记单词与我的词书模块机制](EnglishOS_记单词与我的词书模块机制.md) | 用户库 v2 迁移、WordbookService、CSV/TSV 导入预览、卡片作答与调度、界面入口、验证结果 |
| [记单词词书模块结构与复习复用约定](EnglishOS_记单词词书模块结构与复习复用约定.md) | 记单词模块与既有复习 / 掌握度体系的复用约定 |
| [隔离 QA 副本应用做界面实机验证](EnglishOS_隔离_QA_副本应用做界面实机验证.md) | 构建期覆盖 bundle id（勿改 PRODUCT_NAME）、ENGLISHOS_DATA_ROOT 限制、禁手工重签、CUA 铁律、静止库基线与 immutable=1 备份核对、MCP 全断时禁脚本绕过 |
| [完成同步记忆 MD 约定](EnglishOS_完成后同步记忆_MD_到本地_memory-docs_目录.md) | 每次任务完成后更新本目录对应记忆文档的约定 |
| [SwiftPM 核心包与离线依赖构建方式](EnglishOS_SwiftPM_核心包与离线依赖构建方式.md) | EnglishOSCore 包结构、测试与 Release 构建命令、内置 GRDB 依赖 |
| [仓库 Git 远端与双端推送约定](EnglishOS_仓库_Git_远端与双端推送约定.md) | origin（GitHub）与 gitee（Gitee）分支映射、提交身份 |
| [导航先刷新状态再切页面栈的时序约定](EnglishOS_导航先刷新状态再切页面栈的时序约定.md) | SwiftUI 页面切换与 @Published 更新顺序 |
| [应用定位与 eospack 内容包形态](EnglishOS_应用定位与_eospack_内容包形态.md) | 应用定位、eospack 结构、PackManager 校验 |
| [开发机语音合成与数据库环境约束](EnglishOS_开发机语音合成与数据库环境约束.md) | say/afconvert、SQLite FTS5、Ollama 环境 |
| [掌握度分级与复习调度统计口径](EnglishOS_掌握度分级与复习调度统计口径.md) | 知识点×能力统计、3/7/14/30 调度、有效样本阈值 |
| [本机 AI 的 Ollama 兼容回环适配器契约](EnglishOS_本机_AI_的_Ollama_兼容回环适配器契约.md) | 127.0.0.1 本机模型适配器与配置 |
| [联网 AI 服务配置与模型可用前提](EnglishOS_联网_AI_服务配置与模型可用前提.md) | 在线模型端点、非推理模型要求与费用口径 |
| [沙盒容器数据目录与本地库核验点](EnglishOS_沙盒容器数据目录与本地库核验点.md) | 运行时容器路径、表结构与全新首启核验 |

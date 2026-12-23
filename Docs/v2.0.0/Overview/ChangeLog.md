# EnglishOS 2.0 · 变更记录

2026-12-23 · 应用版本由 2.0.0（2）升至 2.0.0（3）并发布本机正式版；统一笔记复用 `note` 表，schema 保持 5；预览课包由 `0.1.0` 升至 `0.2.0`，内容版本保持 `cv.eos2.preview.0.1.0`。

## 正式版发布 2.0.0（3）（2026-12-23）

- 版本与兼容：`App/Info.plist` 的 `CFBundleShortVersionString` 保持 `2.0.0`、`CFBundleVersion` 由 2 升至 3；`PackManager.clientVersion` 保持 `2.0.0` 以兼容课包与备份版本比较；`README.md` 与 [Notes-Design.md](Notes-Design.md) 同步为 2.0.0（3）；schema 保持 5，无新增迁移。
- 构建与签名：arm64 Release `xcodebuild` 返回 `BUILD SUCCEEDED`（exit=0）；默认 ad-hoc 与 hardened runtime，entitlements 保留沙盒、联网客户端、用户选择文件读写与麦克风权限，无 `get-task-allow`；`codesign --verify --deep --strict` 通过，内嵌 `V2Preview.eospack` 与源文件 SHA-256 一致（0.2.0，8 课）。安装包 `build/EnglishOS-2.0.0.zip` 与 `~/Downloads/EnglishOS-2.0.0.zip` 同为 47,583,106 字节，SHA-256 `0547229949ae3d79c2963c6ea837f794439c43e1bb24e77823af5e3d4171c6de`，`unzip -tq` 无错误；两者为忽略文件，不进入 Git。
- 测试：补齐两个课包目录后全量核心 133 项 0 失败 0 跳过（176.052 秒）；`Tools/build_v2_preview_pack.py --check` 清单一致、`migration-test.py` PASS（33 张旧表）、`prototype-test.cjs` 46 项 PASS；`NoteTests` 8/8。
- 安装与真实库核对：替换前备份旧应用、整份学习档案与旧安装包至 `~/Library/Application Support/EnglishOS-2.0.0-b2-rollback.L5UJsi/`（含 `before.sqlite` 快照）。启动正式版后真实库 `integrity_check=ok`，schema 迁移记录保持 5 条；`learning_record=3` 与 `user_word=74` 和备份逐行 diff 一致，`vocabulary_plan_item=60`、`note=0`、`favorite=0`、`review_task=0`、`eos2_resume=0` 保持；内置 `EOS2-PREVIEW` 由 0.1.0 第 1 代升级为 0.2.0 第 2 代 active；`eos2_plan` 由 2 行变 3 行，旧 `eos2.2026-12-23.r1` 归档并生成 `r2`（rules 由 `eos2.plan/1` 升为 `eos2.plan/2`），属正常升级。新首页显示今日学习与“记笔记”入口，设置页可达。
- 边界：本机 ad-hoc 正式版，未做 Developer ID 公证或商店发布；真实学习库只做启动与只读核对，未执行笔记写入或破坏性操作；未覆盖边界见 [Test-Report.md](Test-Report.md) 与 [Pending-Issues.md](Pending-Issues.md)。

## 统一学习笔记（`2026-12-23`）

- 新增统一笔记核心 `NoteService`：支持词条 `word`、词义 `word_meaning`、课程 `v2_lesson`、步骤 `v2_step`、今日表达 `v2_expression` 五类目标。规范化换行与首尾空白、保留内部换行，限制 2,000 字，空白保存等同删除，更新保留 `created_at`，同目标重复行读取去重、保存压缩，删除幂等，非法目标拒绝；未知旧 `ref_kind` 原样保留并在界面只读展示。
- 复用现有 `note` 表及备份/恢复/清空清单，不新增迁移，schema 仍为 5。笔记只写本机 `note` 表，不调用 AI、不联网、不影响学习记录、掌握度、今日计划与复习。
- 保留 `LearningService`、`VocabularyService` 原笔记 API 签名并由统一服务实现；经典词典与经典单词模块保存改走统一校验，超长/空目标/数据库错误不再显示成功，清空正文提示“笔记已清除”。
- 新增统一编辑弹窗 `V2NoteEditorSheet`、内联摘要 `V2NoteInlineSummary` 与应用内删除确认卡片 `V2NoteDeleteConfirmCard`：今日表达卡、课程详情、2.0 步骤页工具栏与题卡可查看/编辑对应笔记；2.0 离线词库保留自动保存，增加字数计数、2,000 字拦截和错误提示；学习中心「笔记」增加搜索、类型筛选、解析标题/副标题/正文/更新时间、编辑与删除确认，收藏计数改用统一笔记数。当前 macOS 的系统 `.confirmationDialog` 在走查工具中不可访问，删除确认统一改为应用内卡片（`DangerButtonStyle`）。
- 发现并修复既有笔记缺口：同目标重复行与空白旧行、无删除/搜索/统一管理入口、2.0 词库自动保存无长度限制、经典保存超长仍假提示成功。
- 新增 `NoteTests` 8 项与设计文档 [Notes-Design.md](Notes-Design.md)；全量核心 133 项 0 失败（4 项外部词包环境跳过），清单/迁移/原型校验与最新改动后的未签名 arm64 Release 编译通过。改用 `xcodebuild` Debug 覆盖唯一 bundle id 的沙盒 QA 副本完成笔记界面走查：今日表达、课程详情、步骤页、2.0 离线词库自动保存/超限/清空、学习中心搜索/筛选/编辑/删除、旧类型只读、经典词典与经典生词本词卡笔记均通过；走查发现系统 `.confirmationDialog` 不可访问，已替换为应用内确认卡片并复测通过。剩余未覆盖项见 [Test-Report.md](Test-Report.md)。该轮开发验证阶段应用版本、已安装应用与真实学习库均未改动；最终随 2.0.0（3）发布，见上节。

### 修改文件

| 路径 | 变更 |
|---|---|
| `Docs/v2.0.0/Overview/Notes-Design.md` | 新增统一笔记设计文档 |
| `Sources/EnglishOSCore/NoteService.swift` | 新增统一笔记模型、规范化、保存/删除/搜索与旧数据兼容 |
| `Sources/EnglishOSCore/Engine.swift` | 引擎公开 `notes` 服务 |
| `Sources/EnglishOSCore/LearningService.swift` · `VocabularyService.swift` | 原笔记 API 改为委托统一服务 |
| `Tests/EnglishOSCoreTests/NoteTests.swift` | 新增 8 项核心/兼容/边界/备份测试 |
| `App/V2Notes.swift` | 新增 App 层笔记模型、解析、保存删除动作、编辑弹窗、内联摘要与应用内删除确认卡片 |
| `App/Theme.swift` | 新增危险操作按钮样式 `DangerButtonStyle` |
| `App/AppStore.swift` · `App/AppStore+V2.swift` | 笔记状态、刷新/重置钩子、统一保存与错误处理 |
| `App/V2TodayView.swift` · `V2CoursesView.swift` · `V2StepView.swift` | 今日表达、课程详情、步骤笔记入口与摘要 |
| `App/DictionaryView.swift` | 2.0 词库笔记统一校验、字数/错误提示与离页刷新；经典词典沿用统一保存 |
| `App/V2CenterView.swift` · `RootView.swift` | 学习中心笔记搜索/筛选/编辑/删除（应用内遮罩确认）与挂载编辑弹窗 |

## 课程教材继续完善（编辑预览，`2026-12-23`）

- 新增 U01、U03–U08 七个编辑预览课次，与既有 U02 组成 8 课 120 步：每课 9 核心步骤、1 个静默替代和 5 个补充练习，含 4 个知识点与听辨、阅读、写作、口语步骤。全部保持 `status=editorial-preview`、`reviewStatus=needs-review`，证据策略仅 `demo`/`selfCheck`，不计正式成绩；未完成审校、许可复核、正式检查题或口语写作诊断。
- 预览清单升至 `englishos.v2-preview/2`，新增 `lessons` 数组，顺序为 `[U02, U01, U03, U04, U05, U06, U07, U08]`；顶层保留 U02 的 `lesson`/`variants`/`budgets`/`silentSubstitutes`，兼容旧单课清单及知识地图引用。
- 核心支持多课次：`V2Curriculum` 增加按课次取课、按单元取课、按四档预算取步与合并换题/静默映射；`V2Planner` 增加 `lessonID` 解析（未知课次抛 `unknownLesson`），非默认课 rules 追加 `|lesson=<lessonID>`，默认课规则串不变；同日切换课次归档旧计划并递增 revision。
- 客户端新增当前课次状态与 `v2_lesson` 偏好：今日页按当前课次显示主标题、目标、核心表达与快练；课程单元页列出该课步骤并可切换为今日课程；专项训练、学习中心与教师页跟随当前课次。
- 新增回归覆盖：8 课 120 步结构与预算/替代/换题映射、旧单课清单兼容、逐课独立排课、未知课次、同日切课归档、U03 静默与换题隔离、U01 九步提交仍 `formal=0`。既有 U02 用例全部保留。

### 修改文件

| 路径 | 变更 |
|---|---|
| `Tools/v2_preview_content.py` | 新增 U01、U03–U08 编辑预览内容源 |
| `Tools/build_v2_preview_pack.py` | 改为多课次生成；课包版本 `0.2.0`，清单 schema/2 |
| `App/Resources/V2Preview.eospack` · `App/Resources/v2_preview_manifest.json` | 重新生成 8 课 120 步预览包与清单 |
| `Sources/EnglishOSCore/V2Curriculum.swift` | 多课次模型、课次/单元/预算解析、`V2Expression` 公开构造、清单校验 |
| `Sources/EnglishOSCore/V2Planner.swift` | `lessonID` 排课、未知课次错误、按课次预算与换题/静默 |
| `App/AppStore.swift` · `App/AppStore+V2.swift` | 当前课次状态、`v2_lesson` 偏好、课次选择与今日计划刷新 |
| `App/V2TodayView.swift` · `App/V2CoursesView.swift` · `App/V2CenterView.swift` · `App/V2TeacherView.swift` | 当前课次动态文案、步骤入口与课时切换 |
| `Tests/EnglishOSCoreTests/V2Tests.swift` | 多课次、兼容、排课、切换与正式成绩边界回归 |

### 行为与数据边界

- 未新增数据库迁移，schema 仍为 5；仅新增偏好键 `v2_lesson`，不改变个人词汇、学习记录或既有 U02 进度。
- 当前课次切换会按现有排课规则归档旧计划并生成新 revision；所有编辑预览步骤仍只写练习记录，`formal=0`。
- 该轮开发阶段应用版本和已安装应用未变；随后随 2.0.0（3）正式版发布，见上节；经典 5,000 词库、词书、笔记、复习与离线能力未改动。
- 本轮未完成新增多课次界面的隔离原生客户端逐页走查：隔离 QA 副本启动后停在 `dyld_start` 并被终止；仅完成核心测试、清单/迁移/原型校验与未签名 Release 编译。

## 正式版后的续作（仅交付代码和文档）

- 作答回执、2.0 步骤和曝光同事务保存，失败保留草稿；旧回执只补索引，不重新评分。历史区分原判定与有效结果，异议后用其余正式证据重算掌握与复习。
- 起点预览有跳过、设备异常或已见题时不更新推荐；说、写显示未测。小结将实际时长、预算和练习证据分开显示。
- 增加原生外观选择，完善播放、口语暂停和书面自评门槛。场景脚本仍可离线完成，练完可额外做两问及本地复盘；可选模型默认关闭，不接收场景答复或录音。
- 资源检查可发现已装预览包的损坏音频；资源中心可从内置包修复预览课，安装、修复或回退切代后刷新课程状态和教师目录，不重排今日计划或清除草稿；上一代标注回退前需校验，不预先承诺完整。
- 恢复先验证备份和旧格式暂存迁移，再写目标保留断点，界面明确提醒草稿会恢复。不新增迁移，不改变课包版本或正式评估资格。
- 词库在目录加载时规范化可搜索字段，查询继续匹配当前已安装词形；2.0 页面保留完整范围、筛选和精确词头优先顺序，不再为排序反复归一化。

## 本机正式版

- 使用原应用标识构建 arm64 Release，保留沙盒与麦克风权限声明，关闭调试权限。安装包仅在本机生成，未公证或发布到应用商店。
- 先在隔离档案验证 schema 2 → 5，再备份旧应用及完整档案并升级；正式版启动后核对了旧学习记录、词书和断点。

## 按交互稿复刻（`078771b` 之后）

- 使用原稿灯塔插画、森林绿与双栏首页；2.0 侧栏只展示七个入口，经典功能保留在设置和菜单。
- 重排课程路线和知识地图、专项训练、词库双栏、场景气泡、教师对话、学习中心及设置；实现预算弹层、快练、专注、起点建议与学习小结。
- 听完才允许无提示提交；按作答号保存草稿和词块顺序，快练不会覆盖每日计划。答错场景时不推进轮次，已见答案的复练不计独立。
- 增加录音、回听及静默替代入口；实际麦克风权限与回放待测。

## 首轮新增（`078771b`）

| 路径 | 内容 |
|---|---|
| `Sources/EnglishOSCore/V2Curriculum.swift` | 2.0 预览清单解析、步骤/场景/单元/分级读取、清单问题检查 |
| `Sources/EnglishOSCore/V2KnowledgeMap.swift` | 知识地图（11/53/233）加载、检索与模块路由 |
| `Sources/EnglishOSCore/V2Planner.swift` | 预算、静默、到期、换题排课与 revision 切换 |
| `Sources/EnglishOSCore/V2Session.swift` | 开题、帮助先落库、幂等提交、断点续接、答案暴露记录 |
| `Sources/EnglishOSCore/V2Scenes.swift` | 三场景两轮对话，只写 `eos2_resume` |
| `Sources/EnglishOSCore/V2Teacher.swift` | 离线讲解、独立 AI 开关、发送个人文本授权、答案泄露校验 |
| `Sources/EnglishOSCore/V2Progress.swift` | 历史、错题、薄弱项、目标进度与暴露组的只读投影 |
| `Tests/EnglishOSCoreTests/V2Tests.swift` | 2.0 核心回归用例 |
| `App/AppStore+V2.swift` | 2.0 状态与动作、步骤现场、场景与教师入口 |
| `App/V2Services.swift` | 运行期装配与预览课包激活 |
| `App/V2TodayView.swift` | 今日学习、计划步骤行、2.0 页面外壳与内容状态条 |
| `App/V2CoursesView.swift` | 系统课程、单元详情、专项训练与知识地图 |
| `App/V2ScenesView.swift` | 场景列表与多轮对话 |
| `App/V2TeacherView.swift` | AI 教师讲解与授权开关 |
| `App/V2CenterView.swift` | 学习中心六页签与暴露说明 |
| `App/V2SettingsView.swift` | 导航模式、教师授权、内容状态、经典入口 |
| `App/V2StepView.swift` | 步骤作答现场、帮助、回执与续接 |
| `App/Resources/v2_preview_manifest.json` · `V2Preview.eospack` · `knowledge_map_v2.json` | 编辑预览清单、预览课包与知识地图 |
| `Tools/build_v2_preview_pack.py` · `Tools/build_knowledge_map.py` | 预览课包与知识地图构建脚本 |
| `Docs/v2.0.0/Overview/screenshots/` | 隔离档案走查截图（客户端实际运行画面） |

## 修改

| 路径 | 变更 |
|---|---|
| `Sources/EnglishOSCore/UserDatabase.swift` | schema 4 → 5，新增 `v5_eos2_plan_and_evidence` 五张表；新增 `migrate(queue:upTo:)` 供隔离档案重放 |
| `Sources/EnglishOSCore/LearningService.swift` | `AttemptRecord` 增加 `contentVersion`；新增 `openAttempt(questionId:)` 供断点续接复用未提交作答 |
| `Sources/EnglishOSCore/BackupService.swift` | 导出、恢复与清空覆盖 `eos2_*` 五张表 |
| `App/AppStore.swift` | 新增 2.0 路由与状态、`NavMode`、`V2Section`、`isClassicPage`、启动按导航模式选择根页面 |
| `App/RootView.swift` | 页面路由覆盖全部 2.0 页面；侧栏增加「2.0 导航」七入口并保留经典入口，避免双高亮 |
| `App/EnglishOSApp.swift` | 新增「2.0」命令菜单与导航模式切换项；引擎与课包改为后台构造，首窗先显示准备状态，失败可重试 |
| `Tests/EnglishOSCoreTests/CoreTests.swift` · `VocabularyMigrationTests.swift` | 断言随 schema 5 与新表更新，未删除或放宽任何用例 |
| `Docs/v2.0.0/Overview/migration-test.py` · `proposal.sql` | 与实际 `eos2_step.variant_group` 对齐 |

## 本轮修复

| 问题 | 位置 | 处理 |
|---|---|---|
| 首次启动停在经典「今天」，没有进入 2.0 今日学习 | `App/AppStore.swift` | 根页面改为按导航模式落位，不再依赖是否已有 `nav_mode` 偏好 |
| 2.0 今日页显示「每日预算 60 分钟」，与实际排课档位无关 | `App/V2TodayView.swift` | 改用本次排课预算并改名为「本次预算」 |
| 同一份计划里同一道题出现两次（换题与补充练习指向同一来源） | `Sources/EnglishOSCore/V2Planner.swift` | 排课按来源 ID 去重，任何排课路径都不能重复排同一来源；新增回归用例 `testPlannerNeverSchedulesSameSourceTwiceInOnePlan` |

## 行为变化

- 首次启动默认进入 2.0 导航（今日学习），可在设置或菜单切回经典视图；经典入口与页面全部保留。
- 2.0 只新增计划、步骤、作答索引与曝光记录；成绩仍由原有评估服务写入。
- AI 讲解默认关闭；开启后模型不可用、超时或回复含答案内容时回退本地教学资源。
- 未审内容在界面与清单上均标记为编辑预览，只能作为练习。
- 排课结果不再为凑满预算重复同一道题；可用内容不足时计划如实变短。

## 数据变化

2.0 增量只新增五张 `eos2_*` 表。安装时从旧结构沿既有迁移链升级；学习记录、个人词书与断点经过升级前后的只读核对。

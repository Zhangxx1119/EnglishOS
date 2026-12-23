# EnglishOS 2.0 · 变更记录

2026-12-22 · 基线应用 2.0.0（2），课包版本未变。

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

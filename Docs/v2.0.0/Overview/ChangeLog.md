# EnglishOS 2.0 · 变更记录

2026-12-22 · 本地工作区变更，未提交、未推送、未发布。应用版本号与课包版本未改动。

## 新增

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

仅在个人库新增五张 `eos2_*` 表；不迁移、不改写既有表数据。真实个人库未在本轮被打开或写入。

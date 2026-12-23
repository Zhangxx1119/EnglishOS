# EnglishOS 2.0 · 交接进度

2026-12-23　统一学习笔记与课程教材继续完善：新增统一笔记核心、学习中心管理及各学习页面入口，复用现有 `note` 表且不新增迁移；U01、U03–U08 七个单元补齐编辑预览课次，与 U02 一起组成八课 120 步多课次预览包。此前已完成按交互稿重做 2.0 原生界面并发布本机正式版 2.0.0（3），旧应用与整份学习档案均已备份，真实库启动核对通过。任务状态见 [Backlog.csv](Backlog.csv)，实测记录见 [Test-Report.md](Test-Report.md)，遗留项见 [Pending-Issues.md](Pending-Issues.md)。

## 按交互稿重做

以已经推送的 `078771b` 为基线，按批准的 HTML 原型重排原生界面，不嵌入网页。首页使用原插画、双栏布局与进度环；七个入口分别对应课程、专项、场景、教师、学习中心与设置等界面，经典功能继续由设置和菜单进入。预算调整、单项快练、专注课堂、起点建议和课后小结已接入；录音提供本页回听和静默改写，实际麦克风授权与回放仍待实测。

快速练习和今日计划采用不同作答号及草稿；组句顺序与音频是否播完可恢复，旧断点仍可读。界面调整未新增迁移；正式版沿用已有 schema 5 迁移，课包版本未变。

## 原生 2.0 首轮交付（基线）

| 范围 | 实现 | 证据 |
|---|---|---|
| 2.0 核心 | 清单与知识地图、排课、作答协调、场景、教师讲解、只读进度投影 | `Sources/EnglishOSCore/V2*.swift` 与 `Tests/EnglishOSCoreTests/V2Tests.swift` |
| 2.0 界面 | 七入口导航、十个 2.0 页面路由、步骤作答现场与内容状态条 | `App/V2*.swift`、`App/AppStore+V2.swift`，截图见 [screenshots](screenshots/) |
| 数据 | 个人库 schema 4 → 5，新增五张 `eos2_*` 表；备份、恢复与清空已覆盖 | [数据库设计](Database-Design.md)、`V2Tests` 升级与备份往返用例 |
| 启动 | 引擎与课包后台构造，首窗先显示准备状态，失败可重试 | `App/EnglishOSApp.swift` |
| 教材 | U02 九步、静默替代、补充与换题以编辑预览课包安装 | `App/Resources/V2Preview.eospack`、`v2_preview_manifest.json` |
| 修复 | 首启根页面、预算文案、同一计划重复排题 | [变更记录](ChangeLog.md) 本轮修复 |

## 正式版后的本地续作（基线 `60265ec`）

- M2-03／M2-05：回执、步骤、曝光和本次断点同事务保存；故障注入验证回滚与重试，旧回执可补链而不重评。异议按剩余正式证据重算掌握和复习，保留原判定。恢复先验证、再事务写入；旧草稿和断点保留，联网与教师授权不恢复。
- M3-02／M3-05：听完或明确使用相关帮助后才能提交，跳过和设备异常不算答错；静默保留口语草稿，可做书面改写。未测齐和已见题不改起点，说、写不定级。
- M4-02／M4-04：学习中心分别显示正式样本、练习、自评和未评估；查看结果、错题换题和正式记录异议不另建成绩表。小结分开报告实际用时和计划预算。
- M5-01／M5-02：三组离线脚本保留，新增可选两问和本地复盘；模型关闭、不可用或结果不合法时不影响离线练习，个人材料仍需独立授权。
- M0-02／M1-04：合成全量课包核对七领域、5,000 词头、5,002 义项、4,597 个去重词形和词音摘要；经典词书、笔记、五档计划核心 9/9。原生 2.0 词库验证精确、词形、中文、空态恢复与 500 词范围；经典客户端逐档切换五种计划，并读回已有词书和义项笔记。
- M6-01：旧格式隔离恢复和旧核心回读 7/7；原生旧版 App 通过原备份的 schema 4 副本读回计划、词书、原题和笔记。
- M1-03：活动课包按实际代次刷新课程状态和教师目录。同一隔离进程把缺示范音的预览包从第 1 代修复为同版本第 2 代，首页告警清除，未审校限制、计划、草稿和成绩原样保留。
- M6-02／M6-03：5,000 词和 360 天合成历史下，词库查词 p95 16.469 ms，今日计划重排 161.629 ms；全量原生隔离档案修复后物理内存峰值读数 219.1M。全量核心 120 项通过，端到端启动和实际起播待测。详见 [测试报告](Test-Report.md)。

## 课程教材继续完善（2026-12-23）

- 教材：新增 [v2_preview_content.py](../../../Tools/v2_preview_content.py)，为 U01、U03–U08 各制作 15 步编辑预览（9 核心 + 1 静默替代 + 5 补充），连同 U02 共 8 课 120 步。每课含 4 个知识点、听辨/阅读/写作/口语步骤、换题与静默替代；全部保持 `status=editorial-preview`、`reviewStatus=needs-review`、`evidencePolicy` 仅 `demo`/`selfCheck`，`formal=0`，只作练习。
- 课包：`Tools/build_v2_preview_pack.py` 改为多课次生成，预览课包升至 `0.2.0`，内容版本仍保留 `cv.eos2.preview.0.1.0`，不清空 U02 草稿或断点；清单 schema 为 `englishos.v2-preview/2`，`lessons` 顺序 `[U02, U01, U03…U08]`，U02 保持 `lessons[0]` 且 `allSteps` 前 15 项顺序不变。
- 核心：`V2Curriculum` 支持多课次加载、按单元取课、四档预算取步与合并换题/静默映射；`V2Planner` 增加 `lessonID` 参数与 `unknownLesson` 错误，非默认课 rules 追加 `|lesson=`，同日切换课次归档旧计划并递增 revision，默认 U02 规则串保持原样。
- 界面：`AppStore` 新增 `v2LessonID` 与 `v2_lesson` 偏好；今日页、课程详情/单元页、专项训练、学习中心与教师页按当前课次动态显示步骤、表达与入口。经典 5,000 词库与原有导航未改动。
- 验证：核心 125 项 0 失败 0 跳过（147.9 秒）；`--check` 清单一致；迁移脚本 PASS；原型 46 项 PASS；未签名 arm64 Release 构建成功。本轮新增多课次界面尝试用隔离 QA 副本走查，但副本进程停在 `dyld_start` 后被 launchd 终止，未完成逐页走查，详见 [测试报告](Test-Report.md)。

## 统一学习笔记（2026-12-23）

- 设计：新增 [统一学习笔记设计](Notes-Design.md)，明确五种 `NoteKind`（`word`、`word_meaning`、`v2_lesson`、`v2_step`、`v2_expression`）的入口、`ref_id`、存储复用到页面验证口径；不包含语音、图片、云同步或分享，不向 AI 或成绩表写入。
- 核心：新增 `Sources/EnglishOSCore/NoteService.swift` 并在 `EnglishOSEngine` 暴露 `notes`；统一逻辑唯一键 `(ref_kind, ref_id)`，规范化 CRLF/CR 与首尾空白、保留内部换行，2,000 字上限，空白保存等同删除，更新保留 `created_at`，读取/列表跳过空白旧行并去重，保留未知旧类型，删除幂等，非法目标拒绝。`LearningService` 与 `VocabularyService` 原笔记 API 签名保留并委托新服务。
- 数据：完全复用 v1 的 `note` 表与既有备份/恢复/清空表清单，`UserDatabase.currentSchemaVersion` 保持 5；笔记写入不调用 AI、不联网，也不写 `learning_record`、`knowledge_mastery`、`eos2_*`、`review_task`。
- 界面：新增 `App/V2Notes.swift`（统一目标/列表模型、编辑弹窗、内联摘要与应用内删除确认卡片 `V2NoteDeleteConfirmCard`）与 `App/Theme.swift` 的 `DangerButtonStyle`；`AppStore` 增加 `v2Notes`、`v2NoteEditor`、`v2NoteSearch`、`v2NoteFilter`，在 2.0 加载、进入今日/课程/步骤/练习、学习中心刷新与数据重置时维护。今日表达、课程详情和 2.0 步骤页接入摘要/编辑入口；2.0 离线词库保留自动保存，增加字数统计、2,000 字拦截与空白清除提示；学习中心「笔记」升级为搜索、类型筛选、类型徽标、解析标题/副标题/正文、更新时间、编辑与删除确认（遮罩确认卡片），未知旧类型只读保留；收藏计数改用统一笔记数。
- 经典兼容：经典词典与经典单词模块保留原输入与保存逻辑，底层改走统一保存，超限或失败不再假提示成功，清空正文提示“笔记已清除”；经典生词本「我的笔记」计数与经典词卡笔记输入区沿用统一服务。
- 验证：新增 `Tests/EnglishOSCoreTests/NoteTests.swift` 8 项通过（复跑 8/8、0 失败、1.667 秒）；全量核心 133 项 0 失败（4 项外部词包环境跳过）；预览清单 `--check`、迁移脚本与原型 46 项通过；最新改动后的未签名 arm64 Release 构建成功（exit=0，仅证明编译）。改用 `xcodebuild` Debug 覆盖 `PRODUCT_BUNDLE_IDENTIFIER=com.xuexin.EnglishOS.notesqa26` 的唯一 bundle id 沙盒 QA 副本完成笔记界面走查：今日表达/课程/步骤、2.0 离线词库自动保存与超限清空、学习中心重启保留/搜索/筛选/编辑/删除确认、旧类型只读、经典词典与生词本词卡笔记均通过；期间发现系统 `.confirmationDialog` 在走查工具中不可访问，替换为应用内确认卡片并重建副本复测通过。明细与未覆盖边界见 [测试报告](Test-Report.md)。该阶段未发布、未覆盖已安装应用；随后随 2.0.0（3）正式版完成打包、替换与启动核对，见下节。

## 正式版 2.0.0（3）发布（2026-12-23）

- 版本：`App/Info.plist` 的 `CFBundleShortVersionString` 保持 `2.0.0`、`CFBundleVersion` 由 2 升至 3；`PackManager.clientVersion` 保持 `2.0.0` 以兼容课包与备份版本比较；`README.md` 与 [Notes-Design.md](Notes-Design.md) 同步为 2.0.0（3），schema 保持 5。
- 构建与产物：arm64 Release `xcodebuild` 返回 `BUILD SUCCEEDED`（exit=0）；默认 ad-hoc 与 hardened runtime，entitlements 保留沙盒、联网客户端、用户选择文件读写与麦克风权限，无 `get-task-allow`；`codesign --verify --deep --strict` 通过。安装包 `build/EnglishOS-2.0.0.zip` 与 `~/Downloads/EnglishOS-2.0.0.zip` 同为 47,583,106 字节，SHA-256 `0547229949ae3d79c2963c6ea837f794439c43e1bb24e77823af5e3d4171c6de`，`unzip -tq` 无错误；两者均为忽略文件，不进入 Git。
- 验证：补齐两个课包目录后全量核心 133 项 0 失败 0 跳过（176.052 秒）；`Tools/build_v2_preview_pack.py --check` 清单一致、`migration-test.py` PASS（33 张旧表）、`prototype-test.cjs` 46 项 PASS；`NoteTests` 8/8。
- 备份与真实库核对：替换前将旧应用、整份学习档案与旧安装包备份至 `~/Library/Application Support/EnglishOS-2.0.0-b2-rollback.L5UJsi/`（含 `before.sqlite` 快照）。启动正式版后真实库 `integrity_check=ok`，schema 迁移记录保持 5 条；`learning_record=3` 与 `user_word=74` 和备份逐行 diff 一致，`vocabulary_plan_item=60`、`note=0`、`favorite=0`、`review_task=0`、`eos2_resume=0` 保持；内置 `EOS2-PREVIEW` 由 0.1.0 第 1 代升级为 0.2.0 第 2 代 active；`eos2_plan` 由 2 行变 3 行，旧 `eos2.2026-12-23.r1` 归档并生成 `r2`（rules 由 `eos2.plan/1` 升为 `eos2.plan/2`），属正常升级。新首页显示今日学习与“记笔记”入口，设置页可达。
- 边界：本机 ad-hoc 正式版，未做 Developer ID 公证或商店发布；真实库只做启动与只读核对，未执行笔记写入或破坏性操作；多课次界面人工走查、教材审校、真人试学等仍未完成，见 [Pending-Issues.md](Pending-Issues.md)。

## 尚未完成

- 八个单元（U01–U08）均已有编辑预览课次，但全部未审校，仍全是练习；正式检查题、许可复核、盲听/变体审校和正式口语写作诊断尚未完成。
- 多课次切换与动态页面的隔离原生客户端人工走查未完成（本轮统一笔记走查已跑通唯一 bundle id 的 QA 副本，但未覆盖多课次路径）；既有截图和界面走查记录来自 U02 单课次版本。
- 统一学习笔记已完成核心测试、编译、隔离界面走查与本机正式版启动核对；未覆盖 VoiceOver、备份导出/恢复/清空界面操作、写入失败注入界面、经典自定义 `word` 词条笔记 UI、真实库笔记写入与破坏性操作，以及 Developer ID 签名公证/商店分发；界面走查只覆盖 [测试报告](Test-Report.md) 中记录的路径。
- 麦克风授权、拒绝、录音回放与设备打断，VoiceOver、真实模型服务和真人试学未验证。
- 已发布本机正式版 2.0.0（3）并替换启动，未做 Developer ID 公证或商店发布；真实学习库仅在备份后做启动与只读核对，未执行破坏性操作，迁移演练仍在隔离档案。

## 复验命令

```bash
# 核心全量测试；补齐两个目录后不再有跳过项
export ENGLISHOS_5000_DIR="$PWD/Tools/out/handoff-5000"
export ENGLISHOS_PACK_DIR="$PWD/Tools/out/handoff-5000/base"
swift test --package-path .

# 结构与原型预演
python3 Tools/build_v2_preview_pack.py --check
python3 Docs/v2.0.0/Overview/migration-test.py Sources/EnglishOSCore/UserDatabase.swift
node Docs/v2.0.0/Overview/prototype-test.cjs

# 未签名 Release，仅验证编译
review_build="$(mktemp -d)"
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$review_build" -destination 'platform=macOS,arch=arm64' \
  ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates \
  CODE_SIGNING_ALLOWED=NO build
```

初次原型走查使用 `com.xuexin.EnglishOS.walkthrough`；续作用另一个唯一标识和沙盒容器。续作签名不含联网与麦克风权限，用于离线应用验收，不代表正式版权限实测。

## 继承的风险

依据 [v1.2.3 遗留项](../../v1.2.3/Vocabulary/Pending-Issues.md) 分派。历史测试不代替本轮验证。

| 原问题 | 承接任务 | 本轮结果 |
|---|---|---|
| Q1、Q8 真实库升级与签名 | M0-03、M6-01、M6-03 | 迁移与破坏性演练仍在隔离档案；本机正式版 2.0.0（3）已备份后替换启动并核对真实库数据，未做 Developer ID 公证或商店分发 |
| Q2 断网实播 | M3-02、M6-02 | 断网零外发已实测；实际听审与设备打断未测 |
| Q3、Q9 教材审校 | M1-02、M3-01、M5-03 | 内容保持编辑预览与未审校标记，未自动发布 |
| Q4 首启激活 | M1-05、M6-02 | 已改为后台构造与可见准备态，实测首窗可响应 |
| Q5 旧界面回归 | M1-04、M4-04 | 经典入口与页面保留；词书、笔记与五档计划已做核心回归，原生逐屏范围见测试报告 |
| Q6 搜索与内存 | M0-04、M6-02 | 检索基准已记录；隔离原生进程有一次全量修复场景峰值，长时间运行与首窗计时未测 |
| Q7 媒体损坏与空间不足 | M2-05、M6-01 | 损坏备份拒绝恢复和同大小坏音频有用例；实际磁盘耗尽未注入 |

## 续作规则

每个里程碑结束后更新 Backlog.csv 的状态，在此按任务号追加实现路径、测试命令及实测结果、剩余风险和下一项。切换会话先核对代码与最近一次记录。遇到阻塞时继续执行不依赖它的任务，未运行不得记为完成。

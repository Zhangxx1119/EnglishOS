# EnglishOS 2.0　技术方案与迁移手册

设计 2.0.0 · 2026-12-22 · 目标 macOS 14+、SwiftUI、SwiftPM、GRDB 和现行本地依赖。此文的类型及 eos2_ 表为拟新增，实施前按本地代码对齐。

## 1　核对依据和资产保护

当前实现基线为 [df0e171](https://github.com/Zhangxx1119/EnglishOS/commit/df0e17115fad8b6b1c1ff54b7220062ed69374d4)。已核对 RootView、Engine、VocabularyService、UserDatabase、PackBuilder 与 [v1.2.3 数据说明](../../v1.2.3/Vocabulary/Database-Design.md)。当前个人库 UserDatabase.currentSchemaVersion 为 4，已注册 v4_week1_and_attempt_drafts。执行前以本地最新迁移号为准。沿用现有 LearningService、ReviewScheduler、Week1Service 与 BackupService。

| 资产 | 复用策略 | 禁止操作 |
|---|---|---|
| 激活内容代 english_content.db | PackManager 选择代，PackBuilder 构建，ContentCatalog 读快照 | 不直接 UPDATE 激活库，不把脚本临时库替换进去 |
| 个人库 english_user.db | UserDatabase 的 GRDB 串行写和迁移、BackupService 导出预览 | 不把词典灌进个人库，不复制活跃 WAL 主文件冒充备份 |
| 词库 | VocabularyService 和个人 WordbookService 各自保留原 ID、提交与队列 | 不按英文拼写合并不同义项、自定义词和历史词 |
| 首周 | Week1Service 继续处理曝光、transfer、断点与回执 | 不把星期或日期重新编号，不将第二周编辑稿激活 |
| 学习 | LearningService、Evaluator、ReviewScheduler、ReportService | 不在 SwiftUI 或 AI 回调另写掌握或统计 |
| 设备与网络 | AudioServices、AIService、NetworkBroker、OfflineChecker | 录音、模型、网络必须独立可关闭，私有正文不进入诊断日志 |

### v1.2.3 兼容要求

- 保留 VocabularyService.presetCandidates(id:) 的 week1、core500、core1000、core2000、core3000、core5000、new4500 / plus4500 和 domain: 分支，原有计划只用稳定标识符关联。不要用旧编辑表重新生成清单。
- 现有 Engine 初始化会调用 activateBundledIfNeeded。首启先展示可响应的原生窗口，由单一初始化任务在后台构造引擎、校验内容并串行切换代次。不得将同一个非线程安全实例随意跨执行器共享。主线程接收阶段状态，校验成功后一次发布就绪实例，重试复用进行中的任务。旧代无法安全读取时只提供等待和修复入口。旧代可用时，学习会话锁定代次至提交或退出。
- 分开记录首窗可见时间、可首次交互时间、词库就绪时间与导入阶段错误。M0 建基线，M6 对比全新、已有完整包、缺八包、损坏媒体和空间不足的隔离档案。空间不足用测试注入，不耗尽主机磁盘。
- audit-readonly.sql 统计激活内容库整体，附加包可能导致总数超过目标值。正式对账需按候选清单稳定 ID 限定 5,000 范围，再按 word_id 关联全部义项。对个人词书另报，禁止通过删除额外词条凑齐总数。

## 2　导航与分层

沿用现有 RootView 和 AppStore，增加可关闭的 navigationV2。先建立稳定语义路由，再替换外观。保存原路由作兜底。以下为远端基线 15 个分支的最低兼容矩阵。

| 原入口 | 2.0 目的地 | 透传参数 |
|---|---|---|
| today | 今日 | 当前日、进行中 task |
| wordbook / customWordbook / dictionary | 专项 → 单词 / 个人词书 / 词典浮层 | plan、wordId、meaningId、来源页面 |
| listening / classroom | 专项听力 / 当前任务课堂 | lesson、题族、草稿、来源模式 |
| writing / reading | 专项写作 / 阅读 | 原题、材料、光标位置 |
| report / review | 学习中心 → 报告 / 复习 | 原筛选、到期队列、能力 |
| resources / models / backup | 设置 → 教材、模型、备份 | 原模型配置与预览流程 |
| courses / courseDetail(id) | 系统课程 → 路线 / 课次 | courseId 及原始详情位置 |

### 模块与数据流

| 组件（拟建） | 输入 → 输出 | 责任与并发 |
|---|---|---|
| LearningMapRepository | manifest、已装代、发布状态 → SkillGraph | 在后台验证无环与引用，按 generation 缓存不可变结果 |
| TaskPlanner | DayClock、偏好、到期项、有效草稿、SkillGraph → PlanSnapshot | 纯函数，可注入时钟。相同输入有相同结果，稳定 ID 打破并列 |
| SessionCoordinator | TaskRef、上下文 → ViewState、Receipt | 统一开始、提示、提交、重入。按任务类型调用唯一旧服务 |
| MediaController | mediaId、代次、权限 → 播放/录音事件 | 互斥播放，取消旧任务，token 防止切页串音 |
| TeacherGateway | 允许的上下文片段、帮助层级 → 已校验讲解 | 离线规则优先，模型选配，epoch 变化丢弃结果 |
| ProgressProjection | 旧服务的有效回执、任务联系、争议 → 报告 | 可重算的只读投影，缺证据返回 unknown |
| SwiftUI ViewModel | 语义路由、快照 → 页面 | MainActor 更新状态，耗时 I/O 和音频处理移出主线程 |

建议接口如下，实际命名服从本地 Swift 约定。

```swift
protocol StudyOrchestrating {
    func plan(for request: PlanRequest) async throws -> PlanSnapshot
    func start(_ step: StepRef) async throws -> SessionState
    func reveal(_ event: HelpRequest) async throws -> HelpPayload
    func submit(_ answer: Submission) async throws -> StudyReceipt
    func resume(_ token: ResumeToken) async throws -> ResumeResult
}
```

PlanRequest 含学习日、锚定档案、预算、静默、任务来源、内容代与规则版本。StepRef 含 stepID、objectiveID、ability、difficulty、domain、sourceID、family、contentVersion。Submission 必带 namespace、attemptID、questionVersion、payload、媒体证据和草稿版本。Receipt 返回同一尝试号、有效分类、解释键、是否计时、下次复习与可继续动作。AI 不构造 Receipt。

## 3　内容契约

将教学内容作为可版本化的只读清单加资源包。先使用独立资源文件与构建器，保持旧 eospack 可读。若扩展格式，先实现版本拒绝与回退，再写新包。课程→单元→课次→步骤为有序树，技能与题目多对多。语法、对话、文章优先使用 PackBuilder 现有 grammar、dialogue、article、phonetics、knowledge_point、question、material_family、rubric 与 answer_variant；不存在的能力先加映射清单，避免重复持有正文。

| 标识 | 用途与约束 |
|---|---|
| skillID / objectiveID | Knowledge-Map 首版编号冻结。后续追加，不用排序重算，替换保留 alias 和迁移说明 |
| lessonID / stepID | 内容 ID 与计划实例 ID 分离。课程迁移记录旧新对应及先修变化 |
| candidateId / wordId / meaningId | V0011 → confirm → m.confirm.1。按 meaningId 绑定义项，跨包显式比对。update、work 保留第二义 |
| family / variantGroup | family 表示同源素材，variantGroup 表示同一答案暴露组，速度、字幕和微调数字默认按已接触处理 |
| mediaID / packID / version | 强制来源、许可、角色、时长、文件摘要、口音、审校状态，媒体缺失不得发听力题 |
| evidencePolicy | demo、assistedOnly、independentEligible、selfCheck，防止教学题计入正式证据 |

随包 Lesson-U02.json 为编辑契约示范，非可直接安装的二进制课包。进入 published 需经过结构校验、语言审校、媒体实播、许可核对、同族泄漏检查和隔离安装。未审内容只能在编辑预览中出现。已知 5,000 表的 805 条关联例句和 971 条搭配为交付快照口径，M0 复查本地差异。已有 926 条优先复听清单不得自动关闭。

**覆盖判定**　installed 为候选与激活词条、义项可联接。playable 要求文件存在、可解码且与媒体清单一致。practiceReady 要求相应能力有已审题、答案规则、所需设备和未失效资源。independentEligible 额外要求不同题族、无泄漏、证据合格。四个字段分别返回原因码，不能用详情页存在来推断全部成立。

## 4　排课、作答和一致性

**排课**　冻结输入快照。按草稿优先、到期日升序、当前意图的薄弱能力、当前课序、稳定 ID 排序。先过滤未装、未审、权限不可用和同源暴露，保留仅教学用途的替代卡。已完成项按稳定 ID 继承，变更预算时用一个写事务归档旧 revision、插入新 revision 并携带关联。并发冲突时读取有效计划，重算一次。剩余时间不足时给短任务，不拆开已开始的口语录音。展示排课理由。

**状态机**　ready → started → done。设备故障或资源缺口走 missing，用户暂缓走 deferred。交卷瞬间在内存显示 submitting，收到已提交的回执才转 done，超时先查旧回执。用户再次练习必须新建 attemptID。same ID + different payload 返回 conflict 并呈现已有结果。

1. 开始时固定内容代、题目版本、题族与作答号。恢复时确认代仍可读，若语义已改则保留旧草稿为只读并提供新题，不将旧答案写进新题。
2. 展示提示、字幕和教师答案前，先通过原有 recordHelp 或对应领域接口持久化事件。写入失败不显示答案。重放、降速、原文分别记录，严格听力题降速后按辅助处理。媒体的完成回调带场次与代次，失败保持未评估。
3. 词汇题只走 VocabularyService，首周迁移只走 Week1Service，旧通用题走 LearningService，个人词书走其原路径。场景选择按意图理解处理，自评不生成口语掌握。
4. 从领域服务内部提取接受相同 Database 写上下文的提交函数，读取既有回执 → 校验版本与帮助 → 原领域原子提交 → 写 eos2_attempt_link → 更新步骤与断点 → 提交。不要嵌套 dbQueue.write。若本地暂不允许共享事务，先沿用原回执唯一键，把步骤作可重建投影，重启按回执补齐，不二次调用评分。直到原子性或恢复方案通过故障注入再放开写入。
5. 争议、删除、重新评估后以旧服务有效结果重算，关联表只有索引信息，不能形成第二套成绩。身份为 namespace + attemptID，统计排除历史计划复制的重复步骤。
6. 继承 ReviewScheduler 的 targetKind、targetId、ability、difficulty 维度。独立证据以 3 天起，满足跨日、跨场景后到 7，再到 14、30。同日最多前进一步；辅助和需重练转下一学习日，未评估不推进。新建分项只在原枚举和备份都支持之后开放。

## 5　存储与可恢复性

proposal.sql 是拟议的个人库增量结构，用于内存预演。由 GRDB 迁移包装执行，版本号在 M0 动态确认。PRD 的 P0 可先用只读路线和内存计划开关演示，验证通过再启动写迁移。

- eos2_plan 按 day_key + revision 唯一，部分索引保证每天仅一份 active。当前是一档一库，多档共库前必须增加 profile_id 并重做所有唯一约束。
- eos2_step 保存步骤实例、内容版本、顺序、替代关系与提交引用。切换静默生成改写步骤，原步骤保留。计划跨版本引用回执时计数按作答号去重。
- eos2_attempt_link 建立个人目标与原回执联系，提交后在同一事务验证引用存在。多态引用由应用层检查，启动巡检漏链和孤链，不跨库建外键。
- eos2_exposure 保存首次曝光，内容侧更换版本也不能自动恢复未见状态。旧版学习记录与首周曝光可先按需联合查询，无法判定来源按已接触处理。
- eos2_resume 仅存可恢复路由、步骤、焦点与内容版本，JSON 采用白名单字段和版本解析。正文草稿仍由原服务持有。清空、导出、恢复与档案切换都覆盖新增表，清除统计缓存和残留录音。
- 模型上下文只包含本题允许信息和用户明确提交的文本，测评隐藏答案。外发需要已有网络与数据权限，缺少权限、超时、输出无法解析、超过成本上限则使用本地解释，不自动转云端。原始录音默认不出设备。仅在用户选择保存时沿用原保存流程。

## 6　迁移执行手册

| 步骤 | 做法 | 停止条件与恢复 |
|---|---|---|
| D1 盘点 | 先看 status、log、上游与本地未提交差异。记录当前迁移号、应用版本、包代、清单版本、词库覆盖、WEEK1 和用户库表结构 | 若本地含未推送代码，基于本地主线集成。禁止拉取覆盖、重置或重复导入 |
| D2 快照 | 先生成完全虚构的旧档案夹具。真实库仅经单独授权才接触。需要快照时按原备份机制或一致性 SQLite backup，停写并验证预览、完整性和可恢复性 | 空间不足、备份失败、比客户端更新的 schema 直接禁止升级 |
| D3 只读兼容 | 在隔离目录用新旧服务读取快照，比对索引、旧路由、草稿、计划及教材状态。运行 audit-readonly.sql 前确认列名 | 缺包保持旧代，提示修复，禁止用 CSV 填库 |
| D4 增量迁移 | 检查已注册迁移和本地版本后追加命名迁移。仅新增表与索引。用同一迁移策略更新 schema 元数据，第二次启动不重复执行 | DDL 失败回滚事务，关闭连接，在新隔离位置验证旧备份 |
| D5 映射 | 按稳定 ID 建立关联，历史无映射时显示原记录，避免补造目标、分数或复习日期。首次生成计划可丢弃重建 | 同 ID 异义、媒体不一致、跨代冲突单列，隔离有问题的素材 |
| D6 校验 | 对比升级前后记录键集与关键列摘要，重启、重复打开、改预算、卸载可选内容、恢复旧备份、关闭开关回归 | 零丢失、零重复、零误授予。不一致时停止推广，保留诊断和原始快照 |
| D7 分批启用 | 新导航、计划持久化、评估写入、教师各独立开关。优先只读，再对新课写，最后老档案分批切换 | 任一关键故障先关闭相关开关，保留兼容的新二进制，切回经典界面 |

**三种回退不可混用**

1. UI 回退只切导航开关，使用认识新 schema 的客户端继续访问个人库。
2. 内容回退只切已校验的包代，历史用户记录按 ID 重联。首次安装没有上一代的包时，恢复原激活清单，缺失内容留可修复状态。
3. 二进制降级不能把新版个人库交给旧程序。先封存升级后副本及增量，再在另一目录恢复旧备份并验证。若期间已有新学习数据，需单独导出、映射与去重后才考虑切换。没有无损合并能力时继续用新客户端的经典模式，禁止静默覆盖。

**验证口径**　比较 favorite(kind,ref_id)、note 关联与正文摘要、review_task 目标与 due_day/interval_days/state、learning_record、vocabulary_attempt、week1_transfer_attempt 的 attempt_id、week1_progress 曝光、用户自定义词书、vocabulary_plan_item 与草稿。仅在一致快照内计算，输出计数和差异编号，不在报告粘贴个人内容。旧备份在临时目录预迁移，拒绝未来版本，保持原文件不变。BackupService 中若仍存在固定 appVersion，读取实际应用元信息并补回归。不得依赖备份携带凭据。

## 7　性能与可观测性

目标机型为用户常用 Apple Silicon Mac。用 5,000 词及合成历史档案分别跑冷、热启动，记录系统、构建、数据量、内存和峰值。目标为热态今日计划 p95 ≤ 300 ms，热态离线查词 p95 ≤ 150 ms，点击到已有本地示范音起播 p95 ≤ 400 ms。先预热 5 次，再做至少 50 次测试，冷态另报。全文索引不可用时保留规范化词头、词形和中文检索，设输入防抖、取消过期任务、分页结果。若未达标先剖析，不靠隐藏或裁减词库过关。

诊断仅写事件类型、内容版本、结果类别、错误码、耗时区间、临时关联号。使用 plan_created、step_resumed、help_revealed、media_failed、submit_committed、submit_replayed、backup_verified 等本地事件。禁止记录原始答题文本、私人笔记、文件绝对路径、密钥或音频。口语权限失败、外部服务失败与学习失败分别统计。

## 8　原生验证入口

从仓库根进入。按 [v1.2.3 说明](../../v1.2.3/Vocabulary/README.md)在同一终端准备隔离资源夹具，无需重新安装到个人库。脚本只接受 Swift 源文件，读取 v1–v4 DDL 在内存模拟，绝不把真实 DB 路径传给它。它不覆盖 GRDB 迁移注册、原生服务或实际升级。

```bash
D=Docs/v2.0.0/Overview
python3 "$D/migration-test.py" Sources/EnglishOSCore/UserDatabase.swift
node "$D/prototype-test.cjs"
swift test --package-path . --filter Vocabulary5000ImportTests
swift test --package-path .
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS,arch=arm64' \
  ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates \
  CODE_SIGNING_ALLOWED=NO build
git diff --check
git diff --cached --check
git status --short
```

按本地测试说明准备 ENGLISHOS_PACK_DIR 和 ENGLISHOS_5000_DIR，夹具缺失标阻塞，过滤结果为 0、全部跳过或缺权限均不算成功。最终验收还需原生 UI、断网、麦克风授权与拒绝、切换档案、备份往返、重启和回退。

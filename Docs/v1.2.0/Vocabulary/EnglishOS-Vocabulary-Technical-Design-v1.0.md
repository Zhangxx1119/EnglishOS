# EnglishOS 单词模块技术方案 v1.0

**评审稿 · 2026-12-21 · macOS 14+ · SwiftUI / SwiftPM / GRDB 7.12**

对应 [单词模块 PRD v1.0](EnglishOS-Vocabulary-PRD-v1.0.md)。核对基线为 GitHub main 的 `a8b2413`。本文定义待实现的改动，供开发者从本地仓库接手。现有工程能力以当前检出的源文件为准。

## 1　先跑通一条用户路径

同事说 “I'll give you an update by four.”。用户从课堂点开 update，先看到名词义，再切换到动词义并收藏。下一次从复习进入时，仍定位到所选的动词义。用户听不懂但能读懂时，只安排听辨。缺少可靠语音识别时，允许回听和自评，不产生独立口语成绩。

实现顺序为核对候选数据、校验小样、义项查询与收藏、义项级复习、首周试用、再扩到 500 词。现有 B01 及扩展课程包必须能继续使用。每一步都能在断网、临时个人库及临时内容目录下单独验证。

## 2　代码现状与改动边界

下列核心文件均位于 `Sources/EnglishOSCore/`。

| 入口 | 当前行为 | 待实现 |
|---|---|---|
| PackSchema.swift、PackBuilder.swift、PackManager.swift | 包格式上限为 1，按课程校验、建库与激活 | 新增格式 2 的词典分支。保留格式 1 的课程路径，词典不编造课时 |
| ContentDatabase.swift、ContentCatalog.swift | 逐包查询并按 ID 聚合 | 结果保留来源、命中原因与义项，区分同词异义与跨包重复 |
| App/AppStore.swift、App/DictionaryView.swift | 部分收藏、笔记、播放和复习操作直接取首个词条 | 绑定所选义项及来源代次，查词与课堂回跳共用选择状态 |
| LearningService.swift、ReviewScheduler.swift | 手动加词默认词头级听力、基础难度。调度器目前将非词汇及非语法目标归为意图 | 新增义项目标分支，同时更新推荐、排程、作答、争议、报表与复习路由 |
| UserDatabase.swift、BackupService.swift | 个人库结构版本 1。旧备份先在副本迁移，再按白名单逐表恢复 | 新增来源关联和学习计划映射。同步结构版本、恢复表清单和清空逻辑 |
| OfflineChecker.swift、ReportService.swift | 依赖已装资源及个人作答 | 补充词典资源探测、目标义项覆盖率和缺题状态。学习与查询数量分开 |

## 3　内容生产与包格式

### 3.1 输入与核对

读取同目录的 [vocabulary.v1.json](vocabulary.v1.json)。每条的 candidateId 用于内容制作，rank 只用于展示顺序，不能用作学习记录主键。生成过程不访问个人学习库。建议在 Tools 下新增只读校验和构建命令，先以本节的 Python 片段复核基线。

从项目根目录运行下列检查。它只检查清单，没有导入数据库或生成正式课包。

```bash
python3 - <<'PY'
import json
from pathlib import Path
rows = json.loads(Path("Docs/v1.2.0/Vocabulary/vocabulary.v1.json").read_text(encoding="utf-8"))
assert len(rows) == len({x["candidateId"] for x in rows}) == 5000
assert len({x["headword"].strip().casefold() for x in rows}) == 5000
assert [x["rank"] for x in rows] == list(range(1, 5001))
assert all(bool(x["gloss"]) == (x["rank"] <= 2000) for x in rows)
assert sum(bool(x["legacyId"]) for x in rows[:500]) == 208
assert sum(len(x["legacySenses"]) for x in rows) == 210
assert sum(bool(x["example"] and x["translation"]) for x in rows) == 60
print("候选词表 v1.0 基线通过")
PY
```

编辑流程先加载现有九包词头和义项登记表。旧项按 legacyId 与原 meaningId 逐一匹配。新增词申请稳定 wordId 与 meaningId，写入独立版本化映射表。映射例为 V0030 → update → m.update.1 / m.update.2。修订 m.update.2 为动词，m.work.2 为名词。保留 legacySenses 原始快照，发布使用已审校数据。词条改名、移动顺序或版本升级时不得重新按行号分配 ID。

**强制分离三类数据**。候选只供编辑。可查询义项需有来源、词性与可核对释义。可训练义项还需教学句、音标、可播放示范、搭配、独立检查和评分依据。缺少检查材料时只显示练习。试用包禁止把示范句原样当成独立复测。

### 3.2 包契约

- 旧格式 1 清单缺少资源类型时按课程处理。新格式 2 显式声明 resourceType 为 course 或 dictionary，填写最低兼容客户端、contentVersionId、依赖、授权、全部文件大小与校验值。先增加格式 2 的解码和验证测试，随后提高上限。未识别类型立即拒绝。
- 课程分支沿用完整课时、题目和评分校验。词典分支要求非空词条和有效义项，拒绝混入课程实体。校验 word、word_meaning、word_form、word_phonetic、word_keyword、phrase、sentence、word_example、media_resource、resource_source 的关联，以及词头、义项与媒体来源。
- 独立训练题放在附属课程包，沿用现有教材题型及作答链路。新增词典包只提供可检索内容。单独安装词典不增加已装课程数，未安装训练材料时可查词、收藏并挂起正式复习。首周情境优先绑定已有教学课时，缺失时使用独立的训练扩展，不能伪造一次正常课程完成。
- 导入顺序为临时展开、清单及依赖预检、建只读库、验证索引和音频、切换活动代次。失败时保留旧代次。相同完整包重复导入复用已有记录。现有作答绑定原内容版本直至退出或提交，媒体路由携带 packId、generation 和 mediaId。

## 4　义项与个人数据

### 4.1 目标身份

复用现有 TargetKey 的四个字段。每个目标只检查一项能力。新增目标类型使用 `word_meaning`，targetId 存稳定全局 meaningId。旧 `word` 行继续显示词级证据，不复制到所有新义项。保留六个 Ability 枚举，分别为 listening、reading、speaking、writing、spelling、pronunciation。

| 场景 | 目标与结果 |
|---|---|
| update 名词听辨 | word_meaning / m.update.1 / listening / basic |
| update 动词口头使用 | word_meaning / m.update.2 / speaking / basic |
| 历史 update 词级记录 | word / update / listening / basic，显示“历史词级记录” |
| 课堂自由表达 | 继续使用原任务目标，同义表达成功不自动给所有涉及的单词升级 |

跨包同 ID、同义项保留多个来源。相同 ID 指向冲突语义时拒绝激活并列出包和 ID。未经审核的多对一映射保留为待确认。卸载扩展词典后重新选取仍可用的来源，不跨义项替换。

### 4.2 建议的个人库迁移

若当前仍为 v1，新增 GRDB 迁移 v2_vocabulary，并同步 currentSchemaVersion。若其他分支已占用版本号，顺延版本并增加从该版本升级的测试。保留现有 knowledge_mastery、review_task 的复合唯一键和 favorite 的二元唯一键。新增结构示意如下。

```sql
CREATE TABLE vocabulary_source (
    meaning_id TEXT NOT NULL,
    source_kind TEXT NOT NULL,
    source_id TEXT NOT NULL,
    created_at REAL NOT NULL,
    PRIMARY KEY (meaning_id, source_kind, source_id)
);
CREATE INDEX vocabulary_source_reverse
    ON vocabulary_source(source_kind, source_id);

CREATE TABLE vocabulary_plan_item (
    plan_id TEXT NOT NULL,
    plan_version TEXT NOT NULL,
    meaning_id TEXT NOT NULL,
    word_id TEXT NOT NULL,
    ordinal INTEGER NOT NULL,
    state TEXT NOT NULL CHECK (state IN ('active','paused','completed')),
    PRIMARY KEY (plan_id, plan_version, meaning_id)
);
```

教学库和个人库按稳定 ID 逻辑关联，不建立跨库外键。收藏使用 favorite(kind='word_meaning', ref_id=meaningId)，笔记使用相同 kind。重复收藏合并来源，取消收藏不自动删除学习证据。删除个人材料时移除该来源绑定、相关私人文本与音频，重算依赖该来源的证据。保留其他来源。

备份恢复需把新增表列入 BackupService 的 userTablesInRestoreOrder。当前逐表恢复依赖表结构一致，迁移后校验列名和顺序，优先显式列名。覆盖旧备份恢复、迁移失败不改原库、清空后无残留、恢复后保留本机激活包及权限重置四类回归。教材回退不回退个人库。旧客户端不直接打开较新的个人库。

## 5　查询与练习流程

1. 使用统一规范键清理首尾空白、大小写和引号，保留原始大小写辅助区分 US 与 us。精确词头或短语优先，同级按当前课义项、来源优先级和稳定 ID 排序。变形、中文短词索引、前缀和近似候选随后返回。FTS 不可用时精确与变形路径仍可用。
2. 查询生成递增请求号。回包时检查请求号和当前代次，迟到结果丢弃。搜索、播放、收藏和复习操作传入同一个选择对象。切换目标后清除错误的旧选择。正式检查禁止搜到未见题、板书和参考答案。
3. 给 LearningService 增加义项级加入复习、查询掌握度、读取笔记接口。旧词头级入口适配历史记录。主任务、全部到期任务和离线检查均须识别新目标，不能只增加界面入口。自动任务按 targetKind、targetId、ability、difficulty 去重，恢复挂起时保留原日期。
4. 提交在同一事务内写作答、证据与调度结果，按 attemptId 处理重复提交。修改稿保留原首答。以有效日期、来源家族和情境判断独立性。重复材料只做复练，设备故障、争议、自评不推进间隔。撤销证据后按原始学习日重算。
5. 沿用 3、7、14、30 天复习节奏与当日自动复习上限。相同目标同能力同难度一天最多推进一次。口语录音与转写绑定 attemptId 和请求号，取消、重录或切题时旧结果失效。没有声学证据时不生成音素分。
6. 离线模式下不联网。报告按清单版本和目标义项聚合。展示可查、可练、已掌握三个数量。正式首答分母排除未评估项，少于五次只给计数。无未见题时显示待补题。

## 6　开发与验收顺序

| 阶段 | 可独立验收的产出 | 对照 PRD |
|---|---|---|
| M0 数据与兼容 | 先跑上方清单检查，再用 50 个词做工程样包。覆盖多义、无音频、冲突 ID、课程先装与词典先装两种顺序、旧备份恢复 | W03、W04、W05、W12、W13、W16、W17 |
| M1 首周路径 | 60 个词的六天练习和第七天迁移任务，接通义项选择、断点、录音自评与反馈 | W01、W02、W06–W11、W14、W15、W18 |
| M2 首批发布 | 复核 208 个原词头，补 292 个新词，逐项核对可学标准、授权、音文和评分反例 | W01–W18 全量复测 |
| M3 扩容 | 逐批扩到 5,000，验证旧包回退、跨包去重、索引和检索性能 | W05、W12、W13、W16、W17 |

在 macOS 隔离目录使用 SwiftPM 和 Xcode 验收。先设定 ENGLISHOS_PACK_DIR 到可用九包目录，核对生产导入测试实际执行。新词典样包另用独立路径，避免污染原课包。建议新增 VocabularyImportTests、VocabularyReviewTests、VocabularyMigrationTests 和词典交互测试。对每次构建记录 Git SHA、包版本、通过和跳过的测试、未验项目及风险。禁止在真实用户学习档案做故障注入。

**交付界限**　此次文档和候选词表可直接进入开发评审。本文所列迁移、接口和测试为后续实现清单，不表示已有 Swift 功能或可导入词典包。

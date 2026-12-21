# 编辑库的建立、生产库映射与安全升级

## 一次完整建库

在仓库根目录执行。仅需 Python 3.9+ 标准库。命令使用 mktemp 创建临时父目录，子目录必须不存在。切勿把导出目录提交。

```bash
D=Docs/v1.2.1/Vocabulary
python3 "$D/build.py"
(cd "$D" && python3 -B -m unittest -v test_build)
OUT="$(mktemp -d)/editorial"
python3 "$D/build.py" --out "$OUT"
printf '%s\n' "$OUT"
```

默认在内存验证。导出包含 editorial.sqlite、teaching.csv、backlog.csv 和 narration.csv。后两项中的配音清单含检查题原文，只在编辑环境使用。重新生成请换空目录。输出目录已经存在会失败，绝不把现有库路径交给编辑脚本。临时编辑库只用于核对与转换，不接入正式搜索、同步和学习记录。

## 输入和主键

[建库脚本](build.py) 按 [SQLite 定义](staging.sql) 生成以下关系。以 [候选清单](../../v1.2.0/Vocabulary/vocabulary.v1.json) 为基线，沿用原有 candidateId、wordId、meaningId，不能根据显示英文或数组位置重新生成旧 ID。

| 编辑对象 | 主键和字段 | 对应资料与用途 |
|---|---|---|
| candidate | cid、rank、lemma、domain、topic、stage、gloss、word_id、legacy、batch | 5,000 个候选，首批外 word_id 留空。排名只用于分组 |
| baseline | mid → cid，原包、原始词性、候选修正词性、IPA、词形数、搭配数、例句数、音频标记 | [baseline.csv](data/baseline.csv) 记录 502 个历史或草稿义项，供比对，不作为发版覆盖指令 |
| lesson、dialogue | day 和 day + line | [sessions.json](data/sessions.json) 每天一课，四句配对对话，重点搭配与句型以 JSON 数组存储 |
| card、inflection | mid + cid 联合引用 baseline，词形按 mid + kind 唯一 | [week1.csv](data/week1.csv) 加上基线英文例句和译文。每词本轮只选一个主义项 |
| listening | family → mid | [listening.csv](data/listening.csv) 的 script、correctZh、distractorZh 只用于听辨出题，显示时打乱选项并持久化顺序 |
| transfer | family → from_day | [transfer.json](data/transfer.json) 的音频原文、情境、必需信息、可接受口语、消息、反例和理由。按来源日核对，复测归 D7 |
| review_queue | mid、state、reviewer、evidence | 全部初始 draft。退回 rework。reviewed 需复核人和证据，仍不表示发布获批 |
| teaching、backlog、narration | 只读视图 | 教学预览、缺项排查、句级配音任务，分别导出 CSV |

**基线口径**　bundledAudio 和 expandedAudio 为词头可关联到非空媒体文件的 0/1 标志，分别指两个内置包，以及再加入八个扩展主题后的样本。diagnostic 标记默认摸底词。forms 和 phrases 按同包 wordId 汇总，examples 按 meaningId 直接关联有双语内容的 teaching/example 句。对多个义项汇总词头时要去重。0 表示此路径没找到关联，仍需查教学课时和跨包引用。

## 复查 SQL

在生成目录内执行 sqlite3 editorial.sqlite 后逐条运行。第一条预期 35/60，第二条应得到 5 个单词，第三条为空。最后一条可用于派单。

```sql
SELECT SUM(b.bundled) AS with_audio, COUNT(*) AS total
FROM card c JOIN baseline b USING(mid,cid);

SELECT lemma,pack FROM backlog
WHERE diagnostic=1 AND bundled=0 ORDER BY rank;

SELECT c.mid,COUNT(DISTINCT l.family) AS n
FROM card c LEFT JOIN listening l USING(mid)
GROUP BY c.mid HAVING n<>2;

SELECT batch,COUNT(*) AS heads,SUM(legacy) AS reused,
       SUM(CASE WHEN trim(gloss)='' THEN 1 ELSE 0 END) AS missing
FROM candidate GROUP BY batch ORDER BY batch;
```

## 从编辑资料到运行时的转换合同

以下为 Qoder 后续实现范围。当前脚本不生成 eospack。生产按已存在的 Tools/vocabulary_tool.py、PackBuilder、PackManager、ContentCatalog 与 UserDatabase 分层处理。

| 目标 | 写入和校验 |
|---|---|
| words、wordMeanings | 旧词沿用所属包，更新其来源或实现明确兼容的扩展引用。新词沿用 w.vNNNN、m.vNNNN.1。核对 lemma、pos、ipaUs、cn、enGloss 与审核状态。不要因为多一个义项而复制词头 |
| wordForms、wordPhonetics、wordKeywords | 词形按 wordId + formType + form 去重；third_person、past、past_participle、gerund、plural 分开。美式音标仅绑定对应口音与音频。中文关键词绑定 meaningId |
| phrases、sentences、wordExamples | 词组绑定词头，保留编辑层目标义项。教学句使用稳定句 ID 和 teaching/example 角色，词例关联准确 meaningId。词典句不得引用课时 |
| media、sources、idMappings | 核对包内相对路径、非空解码、时长、字节、校验值、来源、许可和版本。candidateId 到词头及义项一对多映射可追踪 |
| 练习资源 | 格式 2 纯词典包禁止包含课程、课时、知识点、题目、答案。教学对话和正式任务走单独课程资源及受控检查读取路径。先核对现有题型支持，再设计兼容结构。检查文本不进入普通 FTS、前缀建议、AI 上下文或发布日志 |
| english_content.db | 由受信包在临时目录重建。校验后切换到新代。不要手改已安装库 |
| english_user.db | 保留当前 v3。待实现断点恢复变更时先核对最新 schema，再采用下一条未占用迁移编号。教材升级不应重置收藏、计划、笔记、证据与复习日 |

**例子**　V0030 有 m.update.1 名词和 m.update.2 动词。本周教学只给前者写例句。V0047 的 m.work.1 动词与 m.work.2 名词也要隔离。旧包第二义词性错误在候选层已有修正，后续需检查详情、发音、导入、收藏与恢复是否统一。旧词级证据不可分摊给新义项。

## 工具改造与版本切换

1. 冻结 v1 清单及其历史测试。新建版本化清单，指定 batchId、版本、输入摘要、目标 ID 集、每项来源、依赖包版本及允许发布的能力。按候选 ID 和目标义项选批。现有生成器只筛默认前 500，单改 new-limit 不会继续选下一批。
2. v1.2.1 的 build.py 是固定批次验证器。后续新增批次应独立配置期望值。保留历史基线，增加第 61 条例句和第 2,001 条合法释义的正向用例。不能删掉重复 ID、越界引用、缺许可和未审草稿检测。
3. 将真实字段从输入写入包再读回比对。对照清单中的 17 个新词教学句，验证例句表和义项关联真实存在。兼容旧客户端，资源缺失只禁用相关能力。不可使用空数组代替覆盖率。
4. 更新启动时的版本判断。当前 Engine 仅按包 ID 判断是否已激活。先验证格式、客户端兼容、依赖与空间，再比较版本并暂存。当本地较新时不降级。同版不同内容提示冲突。校验失败保留上一代与可见原因。
5. 在临时副本做 v2 → v3 → 下一版、旧备份恢复和失败回滚。恢复使用显式列名及字段默认值。新客户端遇到未知较新结构时拒绝改写并提供恢复说明。已发布旧客户端不能被新文档改变行为，升级前保留独立备份。

## 作答一致性

- 新增断点信息时按 attemptId 保存 planId、meaningId、ability、材料族与资源版本、选项次序、输入、帮助事件、开始日和更新时间。先恢复原 ID。显式放弃才关闭原题，禁止按 meaning_id 删除其他能力草稿。
- 在一次 GRDB 写事务内条件更新未提交的作答，检查受影响行数。首次成功才写证据、计数、复习任务和可重放回执。重复调用直接返回相同回执。任一步失败整笔回滚。若有新表，在备份、恢复和清空逻辑中同步维护。
- 按义项、能力、难度分开更新。初次独立和稳定掌握分别统计。相同来源不因更换声线晋级。按不同日期和独立情境验证 3、7、14、30 天各阶段。学习日内最多晋级一次。
- 自动复习可排分钟取全天剩余、当前时段剩余与 max(0,min(15,日预算/2) − 已完成自动复习 − 尚未消耗的预留) 的最小值。课程与词汇共同扣减，同一项从预留转为完成时不能重复扣减。手动加练另计。

## v1.2.1 实施记录（2026-12-21）

### 个人库迁移 v4

- `UserDatabase.currentSchemaVersion = 4`，迁移 `v4_week1_and_attempt_drafts` 为纯新增列/表，不重写旧行；旧行新列取默认值。
- `vocabulary_attempt` 新增恢复字段与回执字段（详见 `ChangeLog.md`），并建部分唯一索引 `idx_vocab_attempt_open_draft(draft_key) WHERE submitted_at IS NULL AND draft_key IS NOT NULL`，防止同一草稿键重复开题；已提交历史行可共享 draft_key 为空。
- 新增 `week1_progress(day,item_kind,item_id,state,first_day,last_day,updated_at)` 记录听辨 done/skipped、卡片 studied、对话 heard、复测预览与提交；`week1_transfer_session` 保存 D7 会话模式/家庭列表/完成时间；`week1_transfer_attempt` 保存复测草稿、音频播放、模式、未见标记、评估详情。
- 备份/恢复/清空：`BackupService.userTablesInRestoreOrder` 已追加 3 张 Week1 表；恢复时同样先对低版本备份副本迁移到 v4，再在单个事务替换用户表并保留 `pack_activation`。临时库已验证 v2/v3→v4 升级、v2 备份恢复、v4 备份恢复/清空；真实库未执行迁移。
- 回退：应用层课包回退只切换 `pack_activation` 指针与内容库代际，不修改个人库；v4 数据保持可用。SQLite 迁移失败由既有 `UserDatabase` 迁移失败错误上报，测试覆盖事务回滚（A4）。

### 内容库与首周包

- `Week1.eospack` 采用格式 2 / resourceType `course`，manifest 版本 `1.2.1`、`minClientVersion: 1.2.1`、`requiredPacks: []`，包含：
  - `sentences` 60 条教学例句（role=`teaching`，ID `w1.ex.<meaningId>`，可进入普通 FTS/查词展示，sourceId `src.week1.v121`）；
  - 独立表 `week1_lesson(6)`、`week1_dialogue(24)`、`week1_card(60)`、`week1_listening(120)`、`week1_transfer(6)`，脚本/答案/干扰项仅存在这些受控表与 `media_resource.text` 中，不进入 `sentence`/`sentence_fts`；`PackBuilder.validateWeek1` 在构建/安装时验证引用与防泄露约束。
  - `media_resource` 新增 `purpose/source_id` 列，记录 210 条配音的用途、声线、口音、时长、字节与清单 SHA-256。
- `ContentDatabase` 对旧内容库（无 `purpose/source_id` 或 Week1 表）保持兼容：按 `columnNames`/`sqlite_master` 判断，不修改已安装库；重新导入/升级通过新代生成。

### 工具版本化与校验

- `Tools/vocabulary_tool.py` 保留 v1 命令与 `Docs/v1.2.0/Vocabulary/vocabulary.v1.json` 校验；新增 `validate-week1`/`build-week1`/`all-v121`，仅读取固定批次 `Docs/v1.2.1/Vocabulary/data`，校验 60 卡/17 新词/122 词形/120 听辨/6 复测/210 配音/语义重复后生成新包；音频缓存位于被忽略的 `Tools/out/week1-audio-cache`，键包含版本/声线/口音/语速/文本。
- `Tools/verify_curriculum.py` 改为向 SQLite 显式列插入（兼容 v1.2.0 后新增的 `review_status`、`resource_type`、`purpose` 等默认列），未删除内容断言；九包验证重新通过。
- 启动/更新检查顺序：解包 → 清单/格式/资源类型/客户端版本/依赖 → 路径/哈希/内容校验 → 空间 → 版本比较（本机较新拒绝降级；同版异内容拒绝并保留旧代；同版同内容幂等或修复）→ 构建临时新代 → 自检/冲突检查 → 事务切换激活代。失败清理新代目录并保留旧活动代与可见原因；`Engine` 启动时仅在本机缺失或内置版本更新/损坏时修复升级，内置较旧不降级，同版异内容保留本机并写启动警告。

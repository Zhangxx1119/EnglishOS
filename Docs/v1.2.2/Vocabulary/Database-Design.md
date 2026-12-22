# EnglishOS v1.2.2 数据与包结构说明

- 日期：2026-12-22
- 个人学习库：沿用 v4（`v4_week1_and_attempt_drafts`），本轮无新 schema 迁移，无需新增回滚脚本。
- 内容包：`VOCAB-CORE` 由 1.2.0 升级到 **1.2.2**；`WEEK1` 保持 1.2.1 未改；不触碰教材侧并行提交。

## 个人库（沿用 v4）

- R1/R2 使用既有 `week1_transfer_attempt.detail_json`（新增可选字段 `oralExplanation`、`messageExplanation`、`reliableOralEvidence`；旧 JSON 解码为 nil，不影响旧记录）。
- R3 使用既有 `week1_progress`（`item_kind='listening_exposure'`、`item_id=family`、`state='revealed'`）与 `vocabulary_attempt.help_json`（事件 `kind='text_revealed'`、`detail=family`）；不需要新增列/表。
- R4 使用既有 `vocabulary_attempt.receipt_json` 与 `week1_progress` 同一写事务；`week1_progress(day, item_kind='listening', item_id=family, state='done')` 与作答/统计/掌握度/复习/回执同事务提交/回滚。
- 升级/回退/恢复边界：包升级与回退只切换 `pack_activation` 与课包代际；个人笔记/收藏/复习日不变（见 `testDictionaryUpgradeAndRollbackPreserveUserData`）；v2/v4 备份恢复与清空见 `VocabularyMigrationTests`。

## VOCAB-CORE 1.2.2 内容结构

- manifest：`packId=VOCAB-CORE`、`packVersion=1.2.2`、`formatVersion=2`、`resourceType=dictionary`、`contentVersionId=cv.VOCAB-CORE.1.2.2.v1`、`minClientVersion=1.0.0`；`requiredPacks=[]`；来源记录 `src.vocabulary.v1` 与 `src.vocab.week1.v122`。
- 数量：292 词、292 义项、34 词形、17 搭配、17 教学句（`w1.ex.<meaningId>`，role=teaching，audioId=`teach.<meaningId>`）、17 wordExamples、309 媒体（292 词头音 + 17 例句音复用自 WEEK1）、311 关键词（新增 17 个搭配中文）、310 manifest 文件（content + 309 media）。
- 17 个首周新词（V0004/V0007/V0013/V0014/V0015/V0016/V0019/V0027/V0031/V0033/V0034/V0035/V0037/V0038/V0045/V0046/V0048）按稳定 `w.vNNNN`、`m.vNNNN.1` 合并：
  - word：pos（中文词性映射为 `v./n./adj./adv./modal/prep.` 等）、ipaUs（来自 WEEK1 卡片，含斜线）、reviewStatus 仍为 `待完善`；
  - meaning：pos、enGloss（中文释义仍为候选 gloss）、reviewStatus 仍为 `待完善`；
  - wordForms：按 kind 生成 `f.<mid>.<kind>`（34 条）；phrases `phrase.<mid>.1`；sentences/wordExamples 关联；
  - 不写入听辨脚本/答案、复测答案、对话文本；听辨媒体仅存在于 WEEK1 包。
- 词典包旧 208 词/210 义项仍只由既有课程包提供；`update`（m.update.1/m.update.2）与 `work`（m.work.1/m.work.2）未被词典包复制或覆盖。
- 回退：升级前代会被 `PackManager` 保留为 `previous`，资源中心可回退；若本机已装更高版本，内置包激活不会降级。

## WEEK1 1.2.1 覆盖与补装

- 词头发音来源：内置 B01+VOCAB-CORE 覆盖 35/60；其余 25 个旧词头分别依赖 B02（5）、B03（1）、B04（2）、B07（7）、B08（7）、B15（3）；17 个新词词头音由 VOCAB-CORE 提供，60 条例句音全在 WEEK1。
- 词头与例句音频独立计数：`Week1Service.audioCoverage` 按 `card.wordId` 对应词条音频与 `card.exampleAudioId` 分别判断；例句可播不计入词头覆盖。
- 补装仅通过资源中心导入既有 1.1.0 课包，不复制词条、不修改 WEEK1；补装损坏/失败时旧激活包与个人数据保持不变。

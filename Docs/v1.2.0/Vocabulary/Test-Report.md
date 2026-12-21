# EnglishOS v1.2.0 单词模块测试报告

- 日期：2026-12-21
- 环境：macOS 27.2.1（arm64）、Xcode 27.2、Swift 6.4.2（Swift 5 语言模式）、系统 SQLite 3.54
- 原则：全部使用临时根目录与临时内容目录，不读写真实个人学习库；未执行任何真实在线 AI 请求。
- 结果：**57 项 XCTest，通过 57，失败 0，跳过 0**（设置 `ENGLISHOS_PACK_DIR`，原扩展课包集成用例实际执行）；`git diff --check` 通过；Release 构建成功。

## 1. 自动化测试命令与结果

```bash
ENGLISHOS_PACK_DIR=/private/tmp/EnglishOS-Review-1.1.0/EnglishOS-Review-1.1.0/Packs \
  swift test --package-path .     # Executed 57 tests, 0 failures, 0 skipped

python3 Tools/vocabulary_tool.py validate --packs <解压九包目录>
# problemsCount = 0；total 5000 / gloss 2000 / legacy 208 / legacySenses 210
# examples 60 / first500 legacy 208 + new 292 / packCheck 208/208, 210/210

python3 Tools/vocabulary_tool.py build-catalog
# App/Resources/vocabulary_catalog.json (1,296,963 bytes, 5000 条)

python3 Tools/vocabulary_tool.py build-pack
# App/Resources/VocabularyCore.eospack：newWords 292，meanings 292，media 292，keywords 294

xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath /private/tmp/englishos-vocab-dd.vFYD8x \
  -destination 'platform=macOS,arch=arm64' ARCHS=arm64 \
  -disableAutomaticPackageResolution -skipPackageUpdates build   # ** BUILD SUCCEEDED **
```

产物路径：`/private/tmp/englishos-vocab-dd.vFYD8x/Build/Products/Release/EnglishOS.app`（临时目录，未覆盖 `DerivedData` 或 `build/EnglishOS-1.0.0.zip`）。

## 2. 测试套件

| 测试套件 | 数量 | 结果 |
|---|---:|---|
| `CoreTests`（原有 1.0/1.1 回归，含 `testAdditionalPacksThroughProductionImporter`） | 40 | 通过 |
| `VocabularyCatalogTests` | 3 | 通过 |
| `VocabularyImportTests` | 4 | 通过 |
| `VocabularyMigrationTests` | 3 | 通过 |
| `VocabularyReviewTests` | 7 | 通过 |
| 合计 | **57** | **通过 57 / 失败 0 / 跳过 0** |

## 3. PRD W01–W18 验收对照

| ID | 结果 | 验证依据 |
|---|---|---|
| W01 | 通过（自动化）/ 部分界面 | `testMultiAbilityEvidenceW02W10W18`（口语自评与文字只记未评估，不请求麦克风）；`testMeaningReviewOfflineAndMissingDictionaryPack`、`testBundledDictionaryPackInstallsAndDoesNotAddCourses`（离线词典/音频/复习）；隔离副本离线界面走查可播放、答题、自评。未做“拒绝麦克风”实机点检（词汇口语不触达麦克风权限） |
| W02 | 通过 | `testMultiAbilityEvidenceW02W10W18`：check 读懂+拼对+听错后 `recommendedPracticeAbility == .listening`，reading/spelling 证据保留 |
| W03 | 通过 | `testFavoritesSourcesNotesAndMeaningIsolationW03W04`：m.update.1 两处来源合并为一条 favorite、两个来源绑定；加 m.update.2 后共 2 个义项；`addMeaningReview` 重复返回同一任务 ID、活动任务 1 条 |
| W04 | 通过 | 同上：work 的 m.work.2 为名词义（n. · 工作（名词）），收藏后重开仍引用该义项与词性；m.work.1 动词历史不受影响。隔离副本 QA 在词卡详情选中 m.update.2 收藏，数据库落库为 `word_meaning|m.update.2|v. · 更新（动词）` |
| W05 | 通过 | `CoreTests.testDictionaryLookupAndPending`（checked / 检查 / check the logs / 随机缺词待查）；`VocabularyCatalogTests`（hear / 听见 / 前缀 hea）；全部本机，无网络 |
| W06 | 通过（自动化）/ 部分界面 | `CoreTests.testDictionaryDoesNotExposeExamRows`、`testHelpUsedRecordsAssistedW06`（用提示记 assisted、不覆盖首次，查询仅 teaching/example）；词汇学习页“看提示（记为辅助）”与顶栏查词标记 `helpUsed` 已实现；词典回跳恢复原题未做界面点检 |
| W07 | 通过（课程）/ 词汇有限 | `CoreTests.testReviewProgressionAcrossDays` 等原回归通过；词汇同能力同来源场景保持 3 天复查（没有虚构第二条未见材料，见 Pending-Issues） |
| W08 | 通过（课程回归） | `CoreTests.testDailyReviewCapT10` 通过；词汇到期数量在词汇首页独立显示，尚未与课程自动复习分钟上限合并调度（Pending-Issues） |
| W09 | 通过 | `CoreTests.testAttemptIdempotencyRetryAndReceipt`；`testPlanOverviewNewRecognitionRetryAndIdempotency` 同一 attemptId 重复提交返回 `alreadyExisted=true`，独立计数仍为 1、复习任务仍为 1；未提交 attempt 可由 `loadActiveAttempt` 恢复 |
| W10 | 通过（自动化） | `testMultiAbilityEvidenceW02W10W18`：口语自评/文字替代提交为 `not_evaluated`，不产生 speaking mastery；旧迟到转写未接入（无 ASR），不适用 |
| W11 | 通过 | `CoreTests.testSpeakingT05FixedTrap`、`testSynonymsT18AndCommitmentTrap`、`testWritingT17CommitmentChange` 原回归通过 |
| W12 | 通过 | `CoreTests.testPackInstallRejectsBadPackages`；`VocabularyImportTests.testDictionaryFormat2ValidationRejectsMixedAndInvalidContent`、`testManifestFormatRules`（缺 resourceType、旧格式、未知类型）、`testConflictSameMeaningDifferentSemanticsIsRejected`、`testDictionaryFirstThenCourseAndRollbackSafe`；失败保持旧包活动 |
| W13 | 通过 | `CoreTests.testPackUpdateAndRollbackKeepsUserData`；`VocabularyMigrationTests.testVocabularyBackupRestoreAndClear`、`testRestoreV2BackupMigratesAndKeepsLegacyState`、`testSchemaVersion3AndUpgradeFromV2PreservesData`；旧 `word` 证据不扩散由 `testFavoritesSourcesNotesAndMeaningIsolationW03W04` 验证，词典包仍活动时清空个人数据保留课包 |
| W14 | 通过 | `testGrowthReportRateThresholdAndReviewCapBoundaries`：4 个有效检查不显示比例、第 5 个后显示 `5/5`；`testMultiAbilityEvidenceW02W10W18`：2 次口语自评计入未评估（自评）且有效为 0 |
| W15 | 通过（自动化 + 离线回退界面） | `CoreTests.testNetworkGateAndBudget` 原回归通过；隔离副本点击 AI 教师返回“内置讲解 · 离线可用”，未发起请求；未连接真实模型做词汇讲解（在线/本机沿用现有门禁） |
| W16 | 通过 | `VocabularyCatalogTests.testBundledDictionaryPackInstallsAndDoesNotAddCourses`：词典包格式 2、课程 28 / 已装 1 / 试题 41 不增加，词条可查；`testMissingDictionaryMediaIsNotReportedOfflineReady` 缺音频报需修复；`testDictionaryFirstThenCourseAndRollbackSafe` 覆盖先词典后课程 |
| W17 | 部分通过 | `testBundledDictionaryPackInstallsAndDoesNotAddCourses`：精确原形（hear）、中文关键词（听见）、前缀建议（hea）在词典包（sentence_fts 为空）下可用；`CoreTests.testDictionaryLookupAndPending` 覆盖变形/短语；未单独关闭 FTS 做 5,000 词性能基准（Pending-Issues） |
| W18 | 通过（自动化目标隔离） | `testMultiAbilityEvidenceW02W10W18`：进度只写当前 meaningId 与 ability，同词其他义项 mastery 为空；沟通任务与指定词任务规则各自判定由既有 Evaluator 回归覆盖 |

## 4. 界面实机走查（隔离 bundle id 副本）

在 `com.xuexin.EnglishOS.vocabqa` 隔离容器中，通过 Computer Use 验证：

- 记单词首页：词库 5000 · 可查 336（starter + 292 词典包）、12 词摸底卡片、首周 60 词 / 第 1 天、今日新词 10 个、今日句型与 3 组搭配；
- 看词识义卡片：选对“sorry”后记为独立完成，显示 3 天后复习日期；
- 离线 AI 教师：显示“内置讲解 · 离线可用”，未触发网络；
- 12 词摸底：限时倒计时、听音理解 → 看词选义 → 3 个口头自评，结果页显示“看懂 4 个，听懂 5 个”与弱项建议，明确“不代表整体词汇量”；
- 词库分类：搜索 update 命中 1 条，打开词卡详情，切换并收藏 m.update.2（数据库核对为 `word_meaning|m.update.2|v. · 更新（动词）`）；
- 成长记录：查询与学习分开统计、四行计数、样本不足 5 只显示次数；
- 数据库核对：`vocabulary_attempt` 1 条独立记录、`knowledge_mastery` 与 `review_task` 各 1 条、`favorite`/`vocabulary_source` 正确。

**未完成的界面点检**：最终增量构建的临时 QA 副本被 macOS 启动服务挂起等待 Gatekeeper 审核（`launched-suspended`），未继续点击系统安全弹窗；之后未对真实学习数据启动新版本。追加的“退出摸底按钮 / 首页默认启用首周计划 / 顶栏查词保留会话”三个小修复由编译、单元测试与代码审查确认，未再做完整界面走查。词卡拼写/听音/搭配/口语界面与词典页义项切换未逐屏点检（核心作答与持久化已由 XCTest 覆盖）。

## 5. 未验证与风险

见 `Pending-Issues.md`。所有结论以本机实际测试与代码行为为准，不把内容清单完整性等同于语言审校或界面全流程验收。

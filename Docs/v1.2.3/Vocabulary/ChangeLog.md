# EnglishOS v1.2.3 变更记录

## 2026-12-22 · 5,000 词离线词库接入

### 资源与构建入口

- 新增 `Tools/sync_vocabulary_5000.py`：校验交付件 SHA-256/冻结基线/清单计数并原子同步 `App/Resources`；支持 `--check`。
- 同步内置资源：`App/Resources/VocabularyCore.eospack` 升级为 `VOCAB-CORE 1.2.3`（2,404,479 字节，SHA-256 `6b83abe1…`）；新增 `App/Resources/VocabularyPlus.eospack`（`VOCAB-PLUS 1.2.3`，4500 词，29,464,517 字节，SHA-256 `912d81c9…`）；`App/Resources/vocabulary_catalog.json` 更新为完整 5000 词清单（1,393,735 字节，SHA-256 `0a5e335c…`）。
- `Docs/v1.2.0/Vocabulary/vocabulary.v1.json` 与旧冻结 SHA 未改；`Tools/vocabulary_tool.py` 增加旧输出防覆盖保护；新增 `Tools/sync_vocabulary_5000.py` 独立入口。

### 核心与数据层

- `Sources/EnglishOSCore/PackManager.swift`：新增 `builtinPlusPackId = "VOCAB-PLUS"`。
- `Sources/EnglishOSCore/Engine.swift`：`init` 新增 `builtinPlusURL`，按 B01 → CORE → PLUS → WEEK1 启动激活。
- `Sources/EnglishOSCore/ContentDatabase.swift`：`allWordEntries()` 批量预取词/义项/词形/关键词/短语/例句，消除 N+1 查询。
- `Sources/EnglishOSCore/ContentCatalog.swift`：词条/媒体映射缓存；`mediaFileURL` 仍实时检查磁盘文件存在性（删除媒体可识别）。
- `Sources/EnglishOSCore/VocabularyService.swift`：
  - 新增 `core1000/core2000/core3000/core5000/new4500` 计划与七领域全库筛选，保留 `week1/core500`；`plus4500` 作为 `new4500` 别名；
  - 新增 `mergedSense/mergedSenses`、`searchCandidates`；详情/任务/作答合并内容库 pos/ipa/enGloss/例句/来源；`VocabularyWordDetail/VocabularyMeaningDetail` 增加 `availableInContent/status`；`VocabularyPlanPreview` 增加 `installedCount/trainableCount`；
  - 非 week1 计划新词按已安装内容就绪筛选；`activatePlan` 写失败回滚不改偏好；
  - `growthReport` 区分候选/有释义/已安装可查/可练/已掌握。
- `Sources/EnglishOSCore/OfflineChecker.swift`：本地词库详情分列各词典包词条数（CORE/PLUS 可识别）。

### 客户端

- `App/AppStore.swift`：内置加载 `VocabularyPlus.eospack` 并传入引擎；资源中心映射/修复/更新/卸载影响区分 CORE 与 PLUS；`importPacks(from:)` 改为后台任务安装并记录耗时/失败列表、主线程刷新；词库搜索改走 `searchCandidates`；计划预览传内容目录；新增已安装词 ID 集合供列表显示；启动警告写入资源提示。
- `App/VocabularyView.swift`：移除“前 2000 条/待补齐/首批500中新增…”等旧硬编码；新增安装/目录状态、词形/中文搜索提示、合并词性/英文释义/音标/例句/来源显示；未安装/无音频时禁用练习；计划/成长覆盖已装/可练/已掌握区分。
- `App/ReportView.swift`、`App/TodayView.swift`：更新“有简义/候选词库”等旧文案；`AppStore.vocabularyTutorFallback` 缺失材料措辞改为“暂无…”。

### 测试

- `VocabularyCatalogTests.swift`：`VocabTestSupport` 增加 `plusPackURL/frozenV1CatalogURL/includePlus`；旧 2,000/60/226 断言读冻结 V1；新增 v1.2.3 清单覆盖/分类测试；更新内置 CORE 版本/预设/领域断言。
- `Week1V122Tests.swift`：CORE 1.2.3 版本与计数（351 词形/171 短语/171 句/171 例句）；保留 17 词读回与 `src.vocab.week1.v122`；句子角色兼容 teaching/example，仍阻止首周脚本泄露。
- 新增 `Tests/EnglishOSCoreTests/VocabularyV123Tests.swift`（3 项）：内置 PLUS 全链路/离线查词/详情合并/计划切换/断点重启/FTS 关闭基准；计划写入失败回滚；九包+CORE1.2.2→1.2.3+PLUS 升级/回退/重升级/数据质量/摘要冲突/坏音频/重启。
- 集成交付包 `Tests/EnglishOSCoreTests/Vocabulary5000ImportTests.swift`（1 项，未改逻辑）。

### 文档

- 新增本迭代 `Development-Plan.md`、`Database-Design.md`、`Development-Progress.md`、`Test-Report.md`、`ChangeLog.md`、`Pending-Issues.md`；更新 `Docs/README.md` v1.2.3 行与记忆文档。

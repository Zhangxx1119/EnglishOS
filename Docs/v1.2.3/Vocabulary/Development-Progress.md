# EnglishOS v1.2.3 开发进度

- 日期：2026-12-22
- 代码基线：GitHub `main` `c67141f` + 本轮未提交工作区改动（本任务要求暂不推送）
- 数据边界：全部实际导入/故障/UI 验证使用临时目录或隔离数据根 `/tmp/eos-v123-ui.*`；真实个人学习库未打开或改写（mtime 保持 2026-12-19 23:02:15）；未发布或覆盖应用。

## 已完成

### M1 资源准备与校验

- 运行 `prepare.py` 成功：ZIP/SHA-256 核对、CSV 逐字节核对、`tools/verify.py` 通过（Catalog/context IDs OK、5,000 简义、805 客户端例句、971 搭配关联；九包 + CORE 1.2.3 + PLUS 1.2.3 全部 OK；trial SQLite 计数 `[5000, 5002, 5000, 5486]`、重复保护与事务回滚 OK）。
- 新增 `Tools/sync_vocabulary_5000.py` 并同步 `App/Resources/vocabulary_catalog.json`、`VocabularyCore.eospack`、`VocabularyPlus.eospack`；`--check` 一致。
- `Tools/vocabulary_tool.py` 增加旧输出防覆盖守卫；`validate` 基线仍 0 问题；`Docs/v1.2.0/Vocabulary/vocabulary.v1.json` 未改。

### M2 核心与服务

- `PackManager` 新增 `builtinPlusPackId = "VOCAB-PLUS"`；`EnglishOSEngine.init` 支持 `builtinPlusURL` 并在 CORE 后激活；`AppStore` 内置读取 `VocabularyPlus.eospack`，资源中心识别/修复/更新/卸载影响区分 CORE 与 PLUS；启动警告显示到资源提示。
- `VocabularyService`：
  - `presets/presetCandidates` 保留 week1/core500，新增 core1000/core2000/core3000/core5000、new4500（V0501–V5000）与七领域全库筛选；
  - `mergedSense/mergedSenses` 合并内容库词性/英文释义/音标/例句；`wordDetail/meaningDetail/makeTask/startAttempt/submitAttempt/buildOutcome` 使用合并结果；详情新增 `availableInContent` 与目录 `status`；
  - `planPreview` 增加 `installedCount/trainableCount`；非 week1 计划新词跳过未安装内容；`growthReport` 分别统计候选/有释义/已安装/可练/掌握；
  - 新增 `searchCandidates` 支持英文原形、中文释义、词形（经内容库 lookup）、短语/例句/搭配离线检索；`activatePlan` 写入失败回滚且不改偏好。
- 性能：`ContentDatabase.allWordEntries()` 批量查询；`ContentCatalog` 词条/媒体缓存，媒体文件存在性调用时检查避免删除漏报。

### M3 客户端 UI

- `VocabularyView`：文案去除“前 2000 条/待补齐”等旧口径；词库列表显示目录状态、已安装/未安装与来源包；搜索提示含词形/中文；详情显示未安装/不可查状态、合并词性/英文释义/音标/例句/来源与目录状态，未安装或音频缺失时禁用对应练习；计划/预览显示已装/可练；成长统计分开显示候选/有释义/已安装可查/可练/已掌握。
- `AppStore` 词库检索走 `searchCandidates`；`importPacks(from:)` 改为 `Task.detached` 后台逐包安装并记录耗时、失败包、完成后主线程刷新；资源中心 CORE/PLUS 依赖与卸载文案；`vocabularyTutorFallback` 不再把缺失材料称“待完善”。
- `ReportView`、`TodayView` 更新数量/“候选词库”旧文案。

### M4 测试与文档

- 更新 `VocabularyCatalogTests`：旧 2,000/60/226 断言改读冻结 V1 清单；新增 v1.2.3 全量清单覆盖/分类测试；更新内置 CORE 版本与预设断言。
- 更新 `Week1V122Tests`：CORE 1.2.3 计数（351 词形/171 短语/171 句/171 例句）与版本断言；保留 `src.vocab.week1.v122` 与 17 词读回；句子角色允许 teaching/example（仍禁止首周听辨/复测脚本）。
- 新增 `Tests/EnglishOSCoreTests/VocabularyV123Tests.swift`：内置 PLUS 启动/重复安装/离线查词/详情合并/计划切换/断点重启/FTS 关闭基准；计划写入回滚；九包 + CORE1.2.2→1.2.3 + PLUS 全量升级、字段质量、回退/重升级、摘要冲突/坏音频失败原子性与重启恢复。
- 集成交付包 `Vocabulary5000ImportTests.swift` 并实际运行通过。
- 新建 v1.2.3 计划/数据库/测试/变更/遗留文档；更新 `Docs/README.md`、`memory-docs/` 与 Qoder 项目记忆。

## 验证状态摘要

- 全量 `swift test`（带 `ENGLISHOS_5000_DIR` 与 `ENGLISHOS_PACK_DIR`）：**86 项通过，0 失败，0 跳过**（327.5s，含与 Release 构建并行时段）；交付包 `Vocabulary5000ImportTests` 单独运行通过（32.4s，较基线 115.1s 优化）。单独运行 V123 基准：首启含 PLUS 6.08s、Engine.lookup 8 词 56.5ms、FTS 关闭 8 词 49.6ms、测试进程 max RSS 约 120.9MiB。
- macOS Release（`CODE_SIGNING_ALLOWED=NO`）：`BUILD SUCCEEDED`，App 内置 4 个资源包（StarterPack/VocabularyCore 1.2.3/VocabularyPlus 1.2.3/Week1 1.2.1）与 v1.2.3 清单；详见 `Test-Report.md`。
- 隔离 UI：未签名 Release 使用临时 `ENGLISHOS_DATA_ROOT` 启动（PID 69511），确认本地词典查 `幂等的` → idempotent 词性/音标/例句/音频按钮/VOCAB-PLUS 来源，查 `lying` → lie 词形解释；记单词顶部显示“候选 5000 · 已装 4836 · 可练 4836”，词库分类显示已安装/未安装徽标；资源中心显示“2 个词典包（VOCAB-CORE 292 + VOCAB-PLUS 4500）、4792 个词条与音频齐全”。真实数据库 mtime 未变。

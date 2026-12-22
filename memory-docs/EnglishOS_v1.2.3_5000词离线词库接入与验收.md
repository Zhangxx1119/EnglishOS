# EnglishOS v1.2.3 5,000 词离线词库接入与验收

- 更新日期：2026-12-22
- 基线：GitHub main `c67141f` + 本轮工作区改动（按授权未提交、未推送、未发布/覆盖应用、真实个人库未触碰，mtime 仍为 2026-12-19 23:02:15）
- 旧冻结基线 `Docs/v1.2.0/Vocabulary/vocabulary.v1.json` SHA-256 仍为 `3a56d2c37412ffcd442aa3e8523f36603f0f7d9a065e699a1a707875c5ea026f`。

## 资源与数据

- 交付解压（`ENGLISHOS_5000_DIR`）→ 新增 `Tools/sync_vocabulary_5000.py` 同步 App 资源：
  - `App/Resources/VocabularyCore.eospack` = VOCAB-CORE 1.2.3（2,404,479 字节，SHA `6b83abe175654eee01a895b08854c45b6be6a0a1232079ee09bd8cf2405fdccf`；292 词/292 义项/351 词形/171 搭配/171 句/171 wordExamples/309 媒体/3 来源含 `src.vocab.week1.v122`；minClient 1.0.0）。
  - `App/Resources/VocabularyPlus.eospack` = VOCAB-PLUS 1.2.3（29,464,517 字节，SHA `912d81c90b4f09f35eec0ef47ba796ef6469294f2ee6a22a5444af170fb7623f`；V0501–V5000 4500 词/4500 义项/4787 词形/591 句/591 wordExamples/4500 媒体；minClient 1.2.1；无课程试题）。
  - `App/Resources/vocabulary_catalog.json`（1,393,735 字节，SHA `0a5e335cf52a44b8359e0397471844be2ba65dfedb04daf14403e4b0b210738e`）：5000 简义（原 2000→全 5000）、5002 义项、805 双语例句、971 搭配关联（953 候选）、7 领域（基础沟通1000/日常生活1000/动作与描述800/职场商务700/软件开发700/讨论与论证500/电商业务300）、5 阶段、状态 释义草案 4792 + 课包待复核 208。
- 全量九包(208/210)+CORE1.2.3+PLUS1.2.3 = 5000 去重词头 / 5002 义项；仅内置 B01+CORE+PLUS = 4836（缺 164 来自 B02–B08/B15）；旧内置基线 336（B01 44+CORE292）；九包+CORE1.2.2 = 500/502。
- 内容字段质量：词条 pos/ipa/audio 5000/5000，义项 cn/pos 5002/5002，词头音频文件 5000/5000；词形 5486（2591 词）；短语 988；内容 wordExamples 982（970 词）；无重复 ID/规范词头/空字段/缺媒体。
- 编辑材料：`review/contexts.csv` 60 原教材 + 745 词典试用 + 4145 待语言审校 + 50 第二周编辑稿；只导入试用与既有资源；`review/pronunciation.csv` 926 条仍待人工复听，未标通过。
- `Tools/vocabulary_tool.py` 增加防覆盖守卫（旧 2,000 简义清单/旧 1.2.2 词包不得覆盖新资源），`validate` 仍 0 问题。

## 代码改动

- 核心：`PackManager.builtinPlusPackId="VOCAB-PLUS"`；`EnglishOSEngine.init` 新增 `builtinPlusURL` 并按 B01→CORE→PLUS→WEEK1 激活；`AppStore` 内置加载 PLUS、资源中心识别/修复/更新/卸载区分 CORE/PLUS、`importPacks` 改为 `Task.detached` 后台安装并记耗时/失败包；启动警告进入 resourceMessage。
- `VocabularyService`：保留 week1/core500；新增 core1000/core2000/core3000/core5000/new4500（plus4500 别名）与七领域全库；`mergedSense/mergedSenses` 合并内容库词性/enGloss/音标/例句；详情 `availableInContent/status`；计划预览 `installedCount/trainableCount`；非 week1 新词按已装内容就绪筛选；`searchCandidates` 支持英文/中文/词形/搭配离线检索；`activatePlan` 写失败回滚且不改偏好；`growthReport` 区分候选/有释义/已安装/可练/掌握。
- 性能：`ContentDatabase.allWordEntries` 批量加载；`ContentCatalog` 缓存词条/媒体映射（`mediaFileURL` 仍实时检查文件存在，删除媒体可识别）。
- UI：`VocabularyView` 去掉“前 2000 条/待补齐”等旧文案，展示目录状态、已安装/未安装、合并词性/音标/英文释义/例句/来源，未安装/无音频禁用对应练习；`ReportView`/`TodayView`/Tutor 同步文案；`OfflineChecker` 词典详情分列 CORE/PLUS 词条数。

## 测试与实测

- `Vocabulary5000ImportTests`（交付包复制）通过：优化后 32.410s（基线 115.095s）。完整覆盖九包→CORE1.2.2→1.2.3→PLUS 重复→回退→重装。
- 全量 `swift test`（带 `ENGLISHOS_5000_DIR` + `ENGLISHOS_PACK_DIR`）：**86 项通过、0 失败、0 跳过**。
- 新增 `VocabularyV123Tests` 3 项：内置 PLUS 搜索/详情/计划/断点重启/FTS 关闭基准；计划写失败回滚；九包升级全量数据质量/回退/重升级/摘要冲突/坏音频/重启数据保留。
- Release 构建命令（CODE_SIGNING_ALLOWED=NO，arm64）`BUILD SUCCEEDED`；bundle 含三份新资源。未签名验证产物，未发布。
- 实测性能/大小：内置启动含 PLUS 首次单独运行 6.02–9.74s（并行构建 25.77s）；九包安装 4.78–7.63s，CORE 升级+PLUS 8.55–17.64s；隔离内置根总计 61MB（packs 60MB：B01 8.0M、CORE 3.6M、PLUS 45M/DB 4.78MB、WEEK1 3.6M）；FTS 关闭 PLUS DB 8 词查询 49.55ms（单独运行；44–58ms 区间），FTS 开启 Engine.lookup 8 词 56.50ms；built-in PLUS 测试进程 max RSS 126.7MB（约 120.9MiB）。
- 隔离 UI（未签名 Release，`ENGLISHOS_DATA_ROOT=/tmp/eos-v123-ui.HWa2lI`，PID 69511 测后停止）：本机词典 `幂等的`→idempotent adj./IPA/例句/音频按钮/VOCAB-PLUS 已安装；`lying`→lie 现在分词解释；记单词顶部 候选5000/已装4836/可练4836，词库分类显示已安装/未安装徽标；资源中心识别 2 词典包 292+4500 4792 词条音频齐全；真实库 mtime 未变。
- 未测/边界：未物理断网抓包/声学听审 5000 音频/人工复听 926 条；未真实设备升级/发布/签名公证；未在 UI 逐页点测全部新计划/详情/收藏/复习及后台文件面板导入；内置启动同步安装未改后台进度 UI；未测内存峰值/长期泄漏。

## 文档

- 新增 `Docs/v1.2.3/Vocabulary/{Development-Plan,Database-Design,Development-Progress,Test-Report,ChangeLog,Pending-Issues}.md`，更新 `Docs/README.md`；本记忆同步 `memory-docs/` 与 Qoder 项目记忆。

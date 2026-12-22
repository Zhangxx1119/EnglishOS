# EnglishOS v1.2.3 测试报告

- 日期：2026-12-22
- 基线：GitHub `main` `c67141f` + 本轮未提交工作区改动
- 环境：Mac arm64，macOS 27.2.1（Darwin 27.2），Xcode 27.2，Swift 6.4.2
- 输入：交付包解压目录 `ENGLISHOS_5000_DIR=…/EnglishOS-5000-Qoder`；九包目录 `ENGLISHOS_PACK_DIR=…`（B01–B08/B15 1.1.0）；应用内置资源 CORE 1.2.3 / PLUS 1.2.3 / catalog v1.2.3
- 数据边界：全部导入、故障注入、回退、重启在临时目录完成；UI 启动使用隔离数据根（`/tmp/eos-v123-ui.HWa2lI`，PID 69511，测试后停止）；真实个人库未打开或改写；未发布/覆盖应用。

## 数据质量与导入统计

| 项目 | 实测 |
|---|---|
| 升级前（仅内置旧 B01 + CORE 1.2.2 + WEEK1） | 336 个去重词条（B01 44 + CORE 292）/ 338 义项（B01 46 + CORE 292）；WEEK1 无词典词条 |
| 升级前（九包 + CORE 1.2.2，交付包回归夹具） | 500 词条 / 502 义项（九包 208/210 + CORE 292/292） |
| 本次新增 | 相对仅内置旧版：+4,664 词到 5,000（含补装八包 164 词 + 新增 VOCAB-PLUS 4,500 词；CORE 1.2.3 为同 ID 内容升级不增词数）；相对九包+CORE1.2.2：+4,500 词 |
| 导入后（九包 + CORE 1.2.3 + PLUS 1.2.3） | **5,000 去重词头 / 5,002 义项**；V0501–V5000 完整；B01+CORE+PLUS 内置组合为 4,836 词，缺 164 词来自其余八包 |
| 重复/异常 | 重复词 ID 0、规范词头重复 0、重复义项 ID 0；空中文释义 0、空词性 0、缺音标 0、缺词头音频 0、缺失媒体文件 0；`update` 次义项 `v.`、`work` 次义项 `n.` 修正保持 |
| 覆盖（内容库） | 中文释义 5,002/5,002；词性 5,000/5,000 词条、5,002/5,002 义项；音标 5,000/5,000；词头音频 5,000/5,000（文件可读）；词形 5,486 条（2,591 词）；短语 988；内容库 wordExamples 982 条（970 词） |
| 覆盖（候选清单） | 5,000 条简义/5,000；805 条双语例句（原教材 60 + 筛入试用 745）；搭配关联 971 条（953 候选有搭配）；7 领域：基础沟通 1000/日常生活 1000/动作与描述 800/职场商务 700/软件开发 700/讨论与论证 500/电商业务 300；状态：释义草案 4792、课包待复核 208 |
| 未导入编辑材料 | `review/contexts.csv` 5,000 行中 4,145 待语言审校 + 50 第二周编辑稿未导入；`review/pronunciation.csv` 926 条待人工复听，未自动标通过 |

## 命令与结果

| 检查 | 命令/方法 | 结果 |
|---|---|---|
| 交付包准备/校验 | `python3 -B Docs/v1.2.3/Vocabulary/prepare.py` | 通过：分卷合并、ZIP SHA `44856bd4…` 通过、CSV 逐字节通过；verify.py 确认 Catalog/context IDs OK、5000 简义、805 例句、971 搭配关联；9 包 + 2 词典全部 OK；trial SQLite `[5000,5002,5000,5486]`、重复保护/事务回滚 OK |
| 资源同步 | `python3 Tools/sync_vocabulary_5000.py && python3 Tools/sync_vocabulary_5000.py --check` | 通过；3 资源 SHA 与交付件一致，冻结基线 SHA `3a56d2c3…` 未变 |
| 旧基线校验 | `python3 Tools/vocabulary_tool.py validate` | 0 问题；旧工具已加防覆盖保护 |
| 交付导入测试 | `ENGLISHOS_5000_DIR=… swift test --filter Vocabulary5000ImportTests` | **通过**（32.410s；优化前基线 115.095s）；九包 → CORE 1.2.2 → CORE 1.2.3 → PLUS 重复安装 → 回退 → 重装；5,000 去重词头/5,002 义项、问题不增加、词条音频存在、lookup 与中文命中 |
| 全量核心测试 | `ENGLISHOS_5000_DIR=… ENGLISHOS_PACK_DIR=… swift test --package-path .` | **86 项通过，0 失败，0 跳过**（最终日志 `/tmp/v123-final-swift-test.log`，327.547s；与 Release 构建并行时段负载较高）；覆盖 Core 40/Week1 13/Catalog 4/Import 4/Migration 3/Review 7/V123 3/Week1V122 11/交付导入 1；九包真实导入与补装 60/60 实际执行 |
| Release 构建 | `xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS,arch=arm64' ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates CODE_SIGNING_ALLOWED=NO build` | `BUILD SUCCEEDED`；App 内置 `VocabularyCore.eospack`（2.3M）、`VocabularyPlus.eospack`（28M）、`vocabulary_catalog.json`（1.3M）、`Week1.eospack`、`StarterPack.eospack` |
| 导入耗时 | 临时档案安装计时（多次运行） | CORE 1.2.3 直接安装约 1.8s；仅内置 + PLUS 首次启动 6.02–9.74s（单独运行），与 Release 构建并行时 25.77s；九包安装 4.78–7.63s；CORE 1.2.2→1.2.3 升级 + PLUS 安装 8.55–17.64s（随系统负载变化）；后台独立进程首次启动因非前台节流观察到约 60s，尚未做启动后台化 |
| 数据库/磁盘大小 | 隔离内置安装根 `/tmp/eos-v123-ui.HWa2lI` | 总计 61MB；packs 60MB：B01 8.0M（DB 520KB）、CORE 3.6M（DB 721KB）、PLUS 45M（DB 4.78MB，4,500 音频）、WEEK1 3.6M（DB 463KB）；用户库主文件/WAL 约 604KB（新档案初始状态） |
| 搜索性能 | XCTest 基准（单独运行最终日志 `/tmp/v123-plus-metric-final.log`） | FTS 关闭的 PLUS 数据库副本（4.78MB）查 8 词（API/resume/record/idempotent/ephemeral/幂等的/库存/lying）49.55ms（约 6.2ms/词；历史单独运行 44.10–58.21ms，并行构建 104.56ms）；FTS 开启、全部已装包 `Engine.lookup` 同 8 词 56.50ms（约 7.1ms/词） |
| 内存峰值 | `/usr/bin/time -l swift test --filter testBuiltInPlus...` | 构建完成后的测试进程 max RSS 126,730,240 字节（约 120.9 MiB），peak memory footprint 56.8MB；含测试框架、临时目录与资源复制，不等同 App 日常常驻内存 |
| 离线搜索与音频文件 | `VocabularyV123Tests.testBuiltInPlus...` | API/resume/record/idempotent/ephemeral/幂等的/库存/lying/checked 全部命中；idempotent=w.v4993/adj./ˌaɪdəmˈpoʊtənt/幂等的；lying → matchedForm + lie 解释；所有返回词条 audioId 均可解析到磁盘文件；词库 searchCandidates 中文、词形、checked 与电商 300 条筛选通过 |
| 详情合并 | 同上 | V0501 someone: pron. /ˈsʌmˌwʌn/、音频可播、availableInContent=true；V5000 adj.；未安装 B02 的 repeat: availableInContent=false/audioAvailable=false；growthReport 候选 5000/有释义 5000/已装 4836/可练 4836 |
| 计划与断点 | 同上 | 预设含 week1/core500/core1000/core2000/core3000/core5000/new4500/7 领域；core500 installed 336（缺 164），core5000 installed 4836；new4500 含 m.v0501.1/m.v2001.1/m.v5000.1；V0501 保存草稿→关闭引擎→无内置包重启→恢复同 attempt/选项→正确提交独立；V2001/V5000 独立证据、收藏、笔记、手动复习跨 7 次计划切换与重启保留 |
| 事务回滚/异常恢复 | `testPlanActivationRollsBackOnWriteFailure`、`testFullNinePack...`、Week1V122 R4 | 计划插入触发器失败：返回 nil、偏好仍 week1、无半写入；CORE 回退 1.2.2 并重升级 1.2.3 收藏/笔记/复习日/掌握度保持；B02 摘要冲突 `sameVersionConflict`、音频篡改 `hashMismatch`、活动代际与用户数据不变；缺失媒体可被 offline checker 发现；重启后全部 5,000 词与用户数据恢复 |
| 冻结旧口径 | `VocabularyCatalogTests` | 旧 V1 清单 5000 候选/2000 简义/208+292 首500/210 legacySenses/60 例句/226 搭配断言保持通过；v1.2.3 新清单单独断言 5000/5002/805/971/7 领域/五阶段 |
| Release 构建验证 | 上述 Release 命令后检查 bundle | `VocabularyCore.eospack` SHA `6b83…`、`VocabularyPlus.eospack` SHA `912d…`、catalog SHA `0a5e…` 进入 `.app/Contents/Resources`；本构建为未签名验证产物，不代表签名/公证/发布 |

## 隔离 UI 走查（未签名 Release + 临时数据根）

- 启动：`env ENGLISHOS_DATA_ROOT=/tmp/eos-v123-ui.HWa2lI …/EnglishOS.app/Contents/MacOS/EnglishOS`（PID 69511）；真实运行进程 PID 18102 未操作，真实库 mtime 保持 `2026-12-19 23:02:15`；启动完成后 `pack_activation` 为 B01 1.0.0、VOCAB-CORE 1.2.3、VOCAB-PLUS 1.2.3、WEEK1 1.2.1 全 active，无 staging 残留。
- 单词与词组（本机词典）：搜索 `幂等的` 得到 `idempotent adj. 待完善`、音标 `/ˌaɪdəmˈpoʊtənt/`、义项 `adj.·幂等的`、搭配 `idempotent operation`、例句 `Is this update idempotent? 这次更新是幂等的吗？`、来源 `VOCAB-PLUS · 待完善 · 已安装`，点击听发音按钮未出现错误提示；搜索 `lying` 显示“`lying` 是 lie 的现在分词”、词形 lies/lay/lain/lying 与来源 VOCAB-PLUS。
- 记单词首页：顶部显示 `候选 5000 · 已装 4836 · 可练 4836` 与更新后的计划说明；词库分类截图确认 5,000 条匹配、计数“候选 5,000 · 有释义 5,000 · 已安装可查 4,836 · 可练 4,836 · 已掌握 0”，列表行显示 `课包待复核`/`释义草案`、`已安装`/`未安装`、来源包（如 repeat/slowly 未安装 B02）。
- 资源中心：截图确认“本地词库：2 个词典包（VOCAB-CORE 292 + VOCAB-PLUS 4500）、4792 个词条与音频齐全 · 已就绪”；首周课程 6 天/60 卡/120 听辨/6 复测齐全；首周词头与例句 35/60+60/60（可选，缺 25 词来自 B02–B08/B15）。
- 未在 UI 中逐项点测：所有新计划卡片切换、词卡详情收藏/笔记/复习按钮、后台资源导入文件面板（本轮改后台任务仅编译验证）、D7/首周完整流程（v1.2.2 已点测，本轮核心回归通过）；以上逻辑由 XCTest 覆盖，未把 UI 未点测项写成通过。

## 未测 / 未验证边界

- 没有物理断开 Wi-Fi/有线网络或抓包验证“断网”；“仅本机”模式开启，查询/音频均走本地文件与本地数据库代码路径；未做真实声学听审、未逐条播放全部 5,000 个合成音频；`review/pronunciation.csv` 926 条（含缩写/重音/数字等）仍待人工复听，未标记通过。
- 未在真实个人设备/真实个人学习库升级或替换安装应用；未跑签名公证分发流程；未推送代码（按授权）。
- 未测全量九包通过系统文件面板的 UI 后台导入流程（导入引擎与失败保留已用临时档案实际测试）；未在 UI 中逐页点击全部新计划/详情/收藏/复习交互。
- FTS 关闭基准在复制出的 PLUS 数据库副本执行（非 UI 全流程）；FTS 开启 Engine.lookup 基准记录于最终日志。
- 内置包首启安装仍在引擎初始化同步执行（未做启动进度界面/后台化），后台独立进程首次启动在当前机器观察到较慢耗时；未测低磁盘空间/真实损坏媒体运行时弹窗全部 UI 分支（核心已有失败原子性与离线检查用例）。
- 未测内存峰值/长期运行泄漏；仅记录导入测试耗时与数据库大小。

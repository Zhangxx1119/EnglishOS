# EnglishOS · Mac 个人英语学习系统

EnglishOS 是一款 **本地优先的原生 macOS 英语学习应用**：课程负责方向，AI 负责因材施教，排课、评分入账、费用和数据权限由产品规则控制。
本项目依据同目录下的 `EnglishOS-PRD-v1.0.md`、`EnglishOS-macOS-Technical-Design-v1.0.md` 与 `EnglishOS-macOS-Design-v1.0.pdf` 实现。

> 当前版本：**1.0.0（1）**，SwiftUI + GRDB.swift 7.12（本地 Vendor），macOS 14+（arm64）。默认基础离线，无需账号、联网或模型即可完成内置 B01 课程。

## 快速开始

```bash
# 1. 运行核心逻辑测试（24 项）
swift test --package-path .

# 2. 构建应用（Release，产物在 DerivedData/Build/Products/Release/EnglishOS.app）
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath DerivedData -destination 'platform=macOS,arch=arm64' ARCHS=arm64 \
  -disableAutomaticPackageResolution -skipPackageUpdates build

# 3. 运行（或使用已打包的 build/EnglishOS-1.0.0.zip 解压）
open DerivedData/Build/Products/Release/EnglishOS.app

# 4. 重新生成内置起步包（需要 macOS 的 say / afinfo / ditto）
python3 Tools/build_b01_starter_pack.py
```

首次启动会把内置 `StarterPack.eospack` 安装为教学库第 1 代快照（只读 `english_content.db`），并在
`~/Library/Application Support/EnglishOS/`（沙盒内为容器目录）创建个人学习库 `database/english_user.db`。

## 功能范围

### 已实现（可实际使用）

| 模块 | 说明 |
|---|---|
| 双库存储 | 只读教学库 `english_content.db`（按代次快照，校验后才切换）+ 可写个人库 `english_user.db`（WAL、串行写、GRDB 迁移、迁移前可回退机制由包管理器保证）。教材与个人记录仅按稳定编号逻辑关联。 |
| 内置 B01 起步包 | 6 节核心课 + 1 个综合任务（B01-X），41 道检查题（听力选择 ×19、口头回应 ×7、阅读 ×7、写作 ×8），44 张词卡（义项、词形、音标、短语、例句、中文关键词），114 段离线示范音频（Samantha 合成 AIFF）。28 个主题目录（B02–B28 标注未安装）。 |
| 教学引擎 | 课内顺序：首次听力 → 口头回应 → 写作 → 阅读 → 其余听力变体；今日推荐一张主卡 + 最多两项「接下来」；支持 5/10/15/20/自定义时长、不能出声/不能听音频条件；到期复习受「≤15 分钟且 ≤预算一半」上限约束；断点续学（草稿、已选答案、已用提示、播放次数）。 |
| 评估规则 | 基于信息点、首次尝试与提示证据；规则引擎覆盖否定、时间、数字、动作、对象、承诺与“说反”陷阱（如把「还没修好」说成 I fixed it、把「更新进度」承诺成「修好」）。先肯定说清的部分，再纠正一个最影响意思的问题。规则与模型建议冲突时回退内置反馈并标记待确认。 |
| 证据与统计 | 一次检查占一个 `attempt_id`；重复提交返回原回执；首次结果不可被重试覆盖；反馈后重试记为辅助完成；同题重做/换声音记为复练不计分母；跳过、自评、设备失败记未评估单列；申诉（争议）暂停证据效力并重算；删除记录后重算。周报按能力分列独立/辅助/待复练/未评估，少于 5 个有效样本只显示次数。 |
| 复习调度 | 首次独立 → 3 天；不同学习日且不同场景独立通过 → 可独立使用 7 天；后续 14 → 30 → 30 天；同目标同能力同难度每天最多推进一次；需要提示/待复练 → 下一学习日；新材料用尽时只给复练；手动单词复习可移出/完成。 |
| 本地词典 | 统一大小写/空白/直弯引号；英文原形、词形映射（checked → check，并解释「过去式或过去分词」）、多词短语、中文关键词倒排（精确 → 前缀 → 包含，按权重排序）；FTS5 可用时用于英文例句辅助检索；未收录词可加入待查清单（绝不外发）；词卡「这个词，我会了吗？」按六项能力展示掌握状态。 |
| 音频与录音 | AVAudioPlayer 分段播放、0.6/0.8/1.0/1.2 变速、句级波形与计时；首播不计帮助、重播/慢放/字幕/原文均记录为提示事件；AVAudioRecorder 仅在点击录音时请求麦克风；失焦/休眠自动停止录音且不自动重开；无声提示、临时录音离题删除、异常退出残留启动清理；AVSpeechSynthesizer 作为已安装系统声音的动态朗读后备。 |
| AI 课堂 | 内置状态机（分支对话、提示阶梯、连续两次困难自动出示示范、自评）；本机 Ollama 适配器（仅 127.0.0.1，需显式启用，自动探测模型列表）；OpenAI 兼容在线服务（Keychain 存密钥、逐项授权与许可代次、日/月额度预留-结算-待核实、80% 警示、超时禁止盲目重发、重定向拦截）。三种模式：基础离线 / 本机 AI / 联网 AI。 |
| 仅本机门禁 | `NetworkBroker` 是唯一出站路径：仅本机开启时阻止全部外部请求并作废授权代次；关闭仅本机后仍需逐项授权与预算检查；设备重新联网不会自动开启在线服务。 |
| 资源中心 / 离线准备 | 校验已装课程的教学、检查题、板书示范音频与媒体文件；列出未安装主题；未来 7 天到期复习可解析校验；本机 AI 单列；显示可用空间与已装占用。支持导入 `.eospack`（格式/版本/依赖/路径/大小/SHA-256/内容引用校验，暂存构建、验证后一次切换代次），支持回退上一完整版本、从内置包修复。 |
| 模型与权限 | 仅本机开关、运行模式三卡片、四项能力真实状态、高级设置（本机 Ollama 端点/探测/选模型；在线服务地址、模型、密钥、价格、日/月额度、三项授权、额度与请求记录）。 |
| 备份与恢复 | 导出：`VACUUM INTO` 一致快照 + 清单 → `.englishbackup`（不包含凭据/授权/临时录音）；预检：只读校验格式、版本、完整性与缺失课包，展示记录/收藏笔记/到期复习数量；恢复：先留可回退副本 → 事务内替换个人表 → 权限重置、仅本机开启、保留本机课包指针；失败不改原数据；损坏备份不动原数据。清空个人数据：二次确认，保留内置课包。 |
| 界面 | 与设计稿 9 个关键状态对应：今天、听力训练、AI 课堂、本地词典、写作练习、学习报告、离线准备、模型与权限、备份与恢复；另有系统课程、课时页、复习页。支持浅色/深色、隐藏标题栏窗口、⌘K 查词、听力页空格重播 / Esc 停止 / Return 提交。 |

### 尚未实现或仅提供接口（诚实清单）

- **受管本机推理进程（XPC + llama.cpp / whisper.cpp）**：未内置模型权重与推理运行时。本机 AI 通过用户显式启用的 Ollama 回环适配器工作；未安装时自动回退内置课堂。真实模型输出未在本机实测。
- **本机语音识别（ASR）**：未接入；AI 课堂支持录音回放 + 文字回答（确认转写）+ 自评（未评估）。`语音识别` 能力显示为未安装。
- **精细发音评测**：未安装，不生成音素分。
- **B02–B28 完整教材**：仅提供 28 个主题目录（课程目标清单）。可导入符合格式的 `.eospack` 扩展；仓库附带一个演示用 `Tools/out/B02-拼读体验包.eospack`（由 `python3 Tools/build_b02_demo_pack.py` 生成，仅含 B02-01 示例课）用于验证主题包导入流程，未附带完整 B02–B28 内容。
- **个人材料导入（PDF/文本/音频）**：`personal_resource` 表与删除/备份规则已建好，界面与派生练习生成未实现。
- **考试/阶段作品独立页面**：综合任务 B01-X 以课时页 + 听说读写四步检查实现；独立“考试中心”与阶段作品未做。
- **菜单栏常驻入口与全局快捷键、学习提醒通知**：未做（应用菜单内提供 ⌘K、⌘1–9 之外的课程/复习入口）。
- **XPC 进程隔离、Developer ID 签名/公证/DMG 分发**：当前为 ad-hoc 签名本地构建；`NetworkBroker` 已在代码层统一门禁，但未做独立联网 XPC 服务。
- **多说话人/扩展词典/听力包**：未附带额外资源包。

## 目录结构

```
EnglishOS/
├── Package.swift                  # EnglishOSCore 库 + 测试（SwiftPM）
├── Vendor/GRDB.swift              # 固定 7.12.0（本地依赖，离线构建）
├── Sources/EnglishOSCore/         # 领域核心（无 SwiftUI 依赖，可单测）
│   ├── Models.swift / PackSchema.swift / Utilities.swift
│   ├── PackBuilder.swift           # content.json → 只读教学库 + 引用校验
│   ├── ContentDatabase.swift / ContentCatalog.swift
│   ├── PackManager.swift          # 暂存 → 校验 → 构建 → 激活/回退 → 清理
│   ├── UserDatabase.swift         # 个人库迁移与偏好/权限代次/统计
│   ├── Evaluator.swift            # 信息点 + 首次尝试 + 帮助证据规则
│   ├── ReviewScheduler.swift      # 3/7/14/30 调度与掌握度计算
│   ├── LearningService.swift      # 作答生命周期、重算、今日计划、复习队列
│   ├── ReportService.swift / OfflineChecker.swift
│   ├── BackupService.swift        # 导出/预览/恢复/清空
│   ├── AIService.swift            # NetworkBroker、Ollama/在线客户端、Tutor 校验
│   └── Engine.swift               # 门面
├── Tests/EnglishOSCoreTests/      # 24 项 XCTest（含 T 系列规则用例）
├── App/                           # SwiftUI 应用目标（同步文件夹）
│   ├── EnglishOSApp.swift / RootView.swift / Theme.swift
│   ├── AppStore.swift / AppStore+Sessions.swift / AudioServices.swift
│   ├── TodayView.swift / ListeningView.swift / ClassroomView.swift
│   ├── WritingReadingViews.swift / DictionaryView.swift / ReportView.swift
│   ├── ResourceViews.swift / LearnViews.swift / FeedbackComponents.swift
│   ├── Info.plist / EnglishOS.entitlements
│   └── Resources/StarterPack.eospack, AppIcon.icns
├── Tools/
│   ├── pack_builder.py            # 课包构建库（say 合成音频 + 清单 + 打包）
│   ├── build_b01_starter_pack.py  # B01 内容源（可复现生成）
│   └── make_icon.swift
├── EnglishOS.xcodeproj
└── README.md
```

## 数据与文件位置

运行目录（`AppPaths.defaultRoot()`）：`…/Application Support/EnglishOS/`

```
database/english_user.db              # 个人学习库（WAL）
packs/<packId>-g<代次>-<id>/          # 课包快照：english_content.db（只读）+ audio/ + pack.json
backups/                              # 导出的 .englishbackup 与恢复前回退副本
staging/                              # 导入/恢复的暂存与临时录音（启动清理）
```

- 课包更新/回退只切换 `pack_activation` 指针；个人记录按稳定编号关联，不随教材变化。
- 恢复备份时不会恢复凭据与授权；恢复后模式回到基础离线、仅本机开启。
- 个人库迁移与清空见 `UserDatabase` / `BackupService`。

## 课包格式（`.eospack`）

ZIP 归档，根目录包含 `pack.json`（清单）、`content.json`（结构化内容）与 `audio/…`（媒体）。

- `pack.json`：`packId`、`packVersion`、`formatVersion`、`minClientVersion`、标题/许可/署名、`requiredPacks`、`contentVersionId`、逐文件 `sha256` 与字节数。
- 安装校验顺序：清单解析 → 编号/版本格式 → 格式版本与客户端版本 → 依赖 → 路径安全（拒绝绝对路径/`..`）→ 大小与 SHA-256 → 内容引用校验（音频/选项/信息点/参考答案/词形/例句）→ 空间 → 暂存构建教学库 → 只读打开 + `integrity_check` + 媒体存在 → 事务提交活动指针。
- 失败分支保持当前版本可用，已生成的临时目录会清理。

## 实机走查记录（2026-12-19）

在沙盒 Release 构建（`com.xuexin.EnglishOS`）上用 Computer Use 实际操作并核对数据库：

- 冷启动自动安装内置 B01 为第 1 代活动课包（28 主题 / 41 题 / 44 词 / 114 媒体）。
- 今天页：时长芯片、当前条件、深绿主卡与「接下来」两项推荐；完成一项后进度、主卡与顺位自动更新。
- 听力训练：播放（已听 1 遍）、选择、提交 → 「独立完成」反馈、揭示原文、`下一项：答应现在就查`；记录与掌握度落库（3 天复习任务）。
- AI 课堂：文字作答「Let me check it now.」→ 独立完成、信息点 3/3、板书展示；B01-05 作答「I fixed it.」→ 待复练 + 「这句话的意思是『我已经修好了』」；「再说一次」改为「Not yet. I'm checking it.」→ 辅助完成（首次：待复练），两条修订保留在同一条作答下。
- 写作练习：`Sure, I'll check it later.` 命中「推到以后」陷阱；「重新改写」提交正确稿 → 辅助完成，原稿保留可回看/恢复。
- 学习报告：分项计数、少于 5 个有效样本只显示次数、洞察与下一步；证据抽屉中「提出异议」→ 争议中·未评估并重算；「删除记录」→ 记录移除并重算。
- 本地词典：顶栏查 `checked` → 词形解释、check 词条、词组、课堂例句、六项掌握面板；「加入复习」「收藏」生效；中文查询「检查」命中 check。
- 资源中心：B01 已就绪（6 节课和综合任务）、B02 未安装、本周复习就绪、本机 AI 状态、可用空间与占用、资源包管理。
- 模型与权限：仅本机开关、三种运行模式、四项能力真实状态（ASR/发音评测未安装，语音合成 41 个英语系统声音）、高级设置（Ollama 端点/探测、在线服务配置、三项授权、额度与用量）。
- 备份与恢复：导出学习备份 → 容器 `backups/` 生成 `.englishbackup`、最近导出卡片与历史记录。
- 复习页：到期单词复习、即将到期的 3 天/下一学习日任务、新材料用尽时显示「复练 · 不产生新独立证据」。
- 系统课程 / 课时页 / 复习页：导航、教学示范播放、讲解要点、各题检查入口与掌握状态。

说明：系统文件选择器（导入 `.eospack`、选择备份文件恢复）与麦克风授权弹窗受自动化限制未在界面层驱动，其校验、恢复、拒绝分支由核心单测覆盖；`.eospack` 解包与备份打包/解包在沙盒内已通过内置安装与导出实测。

## 自动化测试覆盖（24 项）

`swift test --package-path .` 覆盖：

- 课包安装、目录完整性、离线检查；损坏包（缺失文件/哈希不符/格式过新/要求更高客户端）拒绝；版本更新与回退保留用户数据。
- 词典：`checked → check` + 形式解释；中文关键词「检查」；短语 `check the logs`；未收录词待查清单；收藏切换。
- 规则评估：T09（`I fixed it.` 命中「已经修好」且给出指定反馈）、T15/T18 同义句接受（`Let me check it now.` / `I'll check it now.` / `Not yet. I'm checking it.`）、T17（`I'll fix it this afternoon.` 命中承诺变化「更新时间 ≠ 修复时间」）、T16 阅读多信息点部分得分保留、承诺推到 `later` 的陷阱。
- 作答幂等与修订：重复提交返回原回执；反馈后重说记为辅助完成并保留首次结果；同题重做记为复练不计分母。
- 复习调度：3 → 7 天（需不同学习日 + 不同场景）、同一天不重复推进、3→7→14→30 纯函数验证、辅助完成次日复习、未评估不推进不记错、到期 10 项且只有 5 分钟时只推荐一个小任务。
- 周报 T23：6 次检查 → 有效 5、独立 2/5、未评估 1、口语脚注；争议与删除后重算；零样本与少于 5 样本不估算比例。
- 今日计划与条件过滤（不能出声/不能听音频）、断点优先恢复、今日时长预算。
- 备份导出 → 修改 → 预检 → 恢复 → 回退副本存在；损坏备份不改变当前数据；清空个人数据保留课包。
- 网络门禁与预算：仅本机优先、模式限制、逐项授权、在途预留占用、日额度耗尽、回环适配器需显式启用且仅限本机地址；Tutor 响应白名单校验；许可代次递增。

## 已知限制与取舍

- 演示音频为 macOS `say` 合成的 AIFF（单说话人），并非真人录音。
- 教材包为单机单档案设计；未实现多用户档案与跨设备同步。
- 在线模型与 Ollama 的真实请求路径已实现但未在本机有模型/密钥的环境实测；界面会如实显示“未就绪/未配置”。
- B02 及以后主题的教学材料需另行按同一 `content.json` 结构制作与审校后打包导入。

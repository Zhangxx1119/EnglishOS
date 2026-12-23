# EnglishOS 2.0 · 学习笔记设计

2026-12-23 · 适用版本 2.0.0（3） · 数据 schema 保持 5

## 1. 目标与范围

笔记用于让学习者在自己的本机记录理解、提示与易错点，不参与作答评分、掌握度、复习调度或学习计划。覆盖以下 2.0 目标：

| 笔记类型 `ref_kind` | 入口 | `ref_id` | 说明 |
|---|---|---|---|
| `word_meaning` | 离线词库词义、经典词典词义、经典单词模块词义 | 词义 `meaningId` | 兼容现有词义笔记 |
| `word` | 经典词典自定义词条 | 用户词条 `wordId`（`uw.` 开头） | 兼容旧 `word` 笔记，只读展示与统一编辑 |
| `v2_lesson` | 课程详情 / 单元页 | `lessonID`（如 `u02`） | 本课目标、结构与提醒 |
| `v2_step` | 2.0 学习步骤页 | `stepKey`（如 `u02.s01`） | 只记录在步骤内容上，不随作答号变化 |
| `v2_expression` | 今日学习「今日表达」卡 | `lessonID` | 今日表达的改写、搭配或使用场景 |

不在范围内：不新增语音笔记、图片笔记、云同步或笔记分享；不向 AI 模型请求内容，也不把 AI 回复自动写入笔记；笔记不写入任何成绩表、掌握度表或 `eos2_*` 作答/计划表。旧版 `ref_kind` 若不在上表内，学习中心仍按只读文本展示，不强制迁移或丢弃。

## 2. 存储与数据契约

复用 v1 已创建的 `note` 表，不改表结构、不新增迁移，schema 保持 5：

```sql
note(id INTEGER PRIMARY KEY AUTOINCREMENT,
     ref_kind TEXT NOT NULL, ref_id TEXT NOT NULL,
     body TEXT NOT NULL, created_at REAL NOT NULL, updated_at REAL NOT NULL)
```

- **逻辑唯一**：同一 `(ref_kind, ref_id)` 只保留一条有效记录。历史上同一目标若已有多条重复行，保存时更新 `id` 最大的一行并删除同目标其余行；读取、列表和笔记数按目标去重。
- **规范化**：写入前把 `\r\n`、`\r` 统一为 `\n`，并去除首尾空白；正文内部换行与空白保留。
- **长度**：`body.count` 最多 2,000 个 Swift `Character`；超长拒绝写入并保留原记录不变。
- **空白即删除**：规范化后为空视为删除该目标的全部记录，返回 `nil`，不会存空行。
- **时间与排序**：新建时 `created_at = updated_at = now`；更新只改 `body` 与 `updated_at`，保留 `created_at`。列表按 `updated_at DESC, id DESC` 排序，跳过规范化后为空的旧行。
- **删除**：按 `(ref_kind, ref_id)` 删除全部同目标行，可重复调用。
- **目标校验**：`ref_kind` 与 `ref_id` 去除首尾空白后都不能为空。
- **备份与恢复**：沿用 `BackupService` 对 `note` 表的整表导出、校验、恢复与清空，无需新增表；导出统计继续使用原口径。
- **离线与隐私**：只读写本机 `english_user.db`，不联网、不触发模型、不进入诊断包；笔记不自动进入 AI 提示词或学习报告。

### 核心接口

新增 `Sources/EnglishOSCore/NoteService.swift`，由 `EnglishOSEngine.notes` 暴露：

- `NoteKind`：`word`、`word_meaning`、`v2_lesson`、`v2_step`、`v2_expression`，带中文类型名。
- `NoteRecord`：`id`、`kind`、`refID`、`body`、`createdAt`、`updatedAt`。
- `NoteServiceError.invalidTarget` / `bodyTooLong(max:)`，使用中文可读描述。
- `body(kind:refID:)`、`body(refKind:refID:)`：读取最新有效正文（规范化为空时返回空串）。
- `save(kind:refID:body:now:) throws -> NoteRecord?`、`save(refKind:refID:body:now:) throws -> NoteRecord?`：统一写入、清空、去重与校验。
- `delete(kind:refID:)`、`delete(refKind:refID:)`：幂等删除。
- `all()`、`rows(kind:)`、`search(_:)`、`count()`：去重、非空、按更新时间倒序的读取接口；搜索对正文、`refID` 和类型名做不区分大小写的包含匹配，空查询返回全部。
- `LearningService.noteBody/saveNote` 与 `VocabularyService.noteBody/saveNote/noteRows` 保留原签名并委托 `NoteService`，保持经典词条、词义笔记与现有测试兼容；写入同样遵守规范化、上限与空白删除规则。

## 3. 客户端结构与交互

### 3.1 数据层

- `AppStore` 增加 `v2Notes`（解析后的统一列表）、`v2NoteEditor`（当前编辑目标）、`v2NoteSearch`、`v2NoteFilter`。
- `refreshV2Notes()` 读取 `engine.notes.all()`，把目标解析为可读标题与副标题：
  - 词义：`lemma` + 词性/中文义项；找不到时显示 `词义 <meaningId>`；
  - 词条：`wordEntry` 的词头；找不到时显示 `词条 <wordId>`；
  - 课程：课次标题 + 单元/级别；
  - 步骤：步骤标题 + 所属课次 + 能力标签；
  - 今日表达：课次标题 + 英文表达；
  - 其他旧类型：标题为 `refID`，标记「其他」，只读展示。
- 统一保存/删除动作调用 `NoteService`，成功后刷新列表；`V2DictionaryView` 自动保存时只写库、不逐键重查列表，进入学习中心时再统一刷新。
- 经典词典「保存笔记」与经典单词模块「保存笔记」改为走统一动作，超长或空目标给出错误提示，不再显示已保存；清除全部文字后提示“笔记已清除”。
- 清空个人数据或恢复备份时，同步清空列表、搜索、筛选与编辑目标。

### 3.2 统一编辑器

`V2NoteEditorSheet` 由 `RootView` 顶层按 `v2NoteEditor` 弹出，也可由学习中心条目打开：

- 头部显示类型图标、目标标题、副标题与「只保存在本机」说明；
- `TextEditor` 编辑正文，默认高度约 160；展示当前字数/2,000，超限用警示色并禁用保存；
- 「保存」：调用统一保存动作；空白正文等同删除并提示“笔记已清除”；失败留在弹窗并显示中文错误；
- 已有笔记时显示「删除笔记」，打开应用内确认卡片 `V2NoteDeleteConfirmCard`（危险按钮 `DangerButtonStyle`）二次确认后删除；当前 macOS 的系统 `.confirmationDialog` 在走查工具中无法读取与操作，因此编辑弹窗与学习中心删除共用应用内确认卡片；
- 关闭按钮不丢弃已保存内容；编辑器不改变作答草稿、计划、掌握度或成绩。

### 3.3 入口

| 页面 | 入口与呈现 |
|---|---|
| 今日学习 | 「今日表达」卡显示已有表达笔记摘要与「记笔记/编辑笔记」按钮 |
| 课程详情 / 单元 | 课次头部显示本课笔记摘要与「记本课笔记/编辑笔记」 |
| 2.0 步骤页 | 工具栏增加步骤笔记按钮；题卡上方显示已有摘要；使用步骤 `stepKey`，不出现于没有内容的占位步骤 |
| 离线词库词义 | 保留原型自动保存输入框，改为统一校验：显示字数，超限不写库并提示；空白自动清除 |
| 学习中心 · 笔记 | 搜索框（标题、副标题、正文）、类型筛选（全部/词义/课程/步骤/今日表达）、类型徽标、解析标题与副标题、正文、更新时间、编辑/删除按钮，删除时显示应用内遮罩确认卡片；区分无笔记与筛选无结果两种空态 |
| 学习中心 · 收藏 | 计数改用统一笔记数，避免旧重复行或空行虚增 |

经典词典与经典单词模块保留原输入样式和保存/取消逻辑，只切换到底层统一服务。AI 教师页不新增笔记入口，也不读取笔记内容。

## 4. 验证口径

- 核心新增 `Tests/EnglishOSCoreTests/NoteTests.swift`：覆盖五种目标保存/读取/更新、规范化、2,000 字边界、空白删除、重复行去重、孤立旧行兼容、删除幂等、空目标拒绝、搜索与排序、旧 API 委托、schema 保持 5，以及备份导出/恢复往返保留新类型笔记。
- 回归现有 `VocabularyReviewTests`、`VocabularyV123Tests`、`VocabularyMigrationTests`、`Week1Tests`、`Week1V122Tests`、`V2Tests` 中原有笔记断言。
- 隔离原生界面走查（2026-12-23）：用 `xcodebuild` Debug 覆盖 `PRODUCT_BUNDLE_IDENTIFIER=com.xuexin.EnglishOS.notesqa26` 构建唯一 bundle id 的沙盒 QA 副本，走查今日表达、课程详情、步骤页、2.0 离线词库、学习中心、编辑弹窗、删除确认、旧类型只读、经典词典与经典生词本词卡；明细与限制见 [Test-Report.md](Test-Report.md)。
- 验证命令见 [Development-Progress.md](Development-Progress.md) 的复验命令。
- 未运行的 VoiceOver、备份/恢复界面操作、真实库操作与签名分发一律记为未验证，不以核心测试、编译或局部界面走查替代完整验收。

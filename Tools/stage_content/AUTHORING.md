# Stage Learning 内容编写规范（作者子任务必读）

目标读者：英语基础薄弱的中文用户（可能不懂什么是谓语、宾语、助动词）。语言要通俗、具体、有耐心，多用“先找谁做事、再看时间词、动词跟着时间变”这类可执行步骤，避免堆砌术语而不解释。

## 1. 你只能改哪些文件

- 仓库根：`/Users/xuexin/Documents/study/project/EnglishOS`（所有命令从这里执行）。
- 只允许在你名下的 `Tools/stage_content/gates_*.py` 与 `Tools/stage_content/parts_*.py` 内写内容。
- 禁止修改 `schema.py`、`validator.py`、`__init__.py`、`build_stage_learning_content.py`、任何 Swift 文件、`Docs/` 下任何文件、其他作者的文件。
- 禁止 `git commit` / `git push` / `git checkout` / 运行 `swift test` / 运行 `build_stage_learning_content.py`（全量构建由主控在所有关卡齐后统一执行）。

## 2. 先读这三个文件

1. `Tools/stage_content/schema.py` — 所有构造函数与自动展开/归一化规则。
2. `Tools/stage_content/validator.py` — 硬校验规则（你的文件必须 0 error 通过）。
3. `Docs/v2.1.0/StageLearning/Roadmap.json` — 找到你负责的关，`topic` 必须逐字等于该关 `topics` 里的字符串；参考 `rule`、`example`、`application`、`demo` 设计教学，但题目 **不得照抄 `demo.prompt`**。

G17 另需精读 `Docs/v2.1.0/StageLearning/EnglishOS-StageLearning-PRD-v2.1.md` 第 5、6 节；G20/G28/G30/G31 另读该 PRD 第 4 节。

## 3. Python 文件组织与模块导出

- 兼容 **Python 3.9**：不要用 `X | Y` 类型标注，不要用 `match/case` 语句，不要用 3.10+ 语法。可用普通 dict/list/f-string。
- 每个 `gates_xxx.py` 导出 `GATES = {"Gxx": make_gate(...), ...}`，**一个 gate ID 只能出现一次**。
- 为控制单次 Write 体积（防输出截断），每个 `.py` 文件最多写 **5 个小节**。超过的拆到同目录 `parts_<你的后缀>_1.py`、`parts_<你的后缀>_2.py` 等，里面只放普通列表常量（如 `G05_SEC_1 = [...]`、`G05_CHECK = [...]`），然后在 `gates_xxx.py` 顶部 `from .parts_xxx_1 import G05_SEC_1` 组装进 `make_gate(...)`。
- `make_section` / `make_gate` 的完整参数签名以 `schema.py` 为准。
- `make_section(gate_id, topic, slug, title, order=..., ...)`：
  - `slug`：小写英文与连字符（如 `"rule-ed"`、`"negation"`），`section.id` 自动生成 `foundation.G17.rule-ed`（稳定锚点，不要带日期或随机数）。
  - `practice`：专项练习 **≥8 题**（建议 8–10 题）。
  - `transfer`：举一反三 **≥4 题**（真实新情境换动词/换主语/换句式迁移，不是照抄 practice 换两个字母；`freeSentence` 建议放这里）。
  - 每个小节的 `practice + transfer` 合计 **至少 3 种不同题型**。
- `make_gate(gate_id, sections, check, prerequisite_text=..., prerequisite_gate_ids=[...], focus_note=...)`：
  - `sections` 按 `order` 1..N 连续编号；Roadmap 每个 topic 都要被覆盖（除 G20 按专门规则外，每个 Roadmap topic 都要有至少 1 个 `required=True` 必修小节覆盖）。
  - `check`：本关检查题池 **≥12 题**（G17 **≥14 题**）。每题必须传 `sec="<本关某个 section 的 slug>"`（例如 `q_choice("...", [...], 1, "...", sec="negation", key=True)`），且 **每个必修小节至少有 1 道 check 题指向它**。
  - `check` 中 `isKeyApplication`（kw `key=True`）**至少 3 道**（建议 3–5 道），标记真正考查“在情境里用出来”的应用题（改句、翻译、改错、情境填空、写句子），不要拿纯术语背诵题标 key。
  - `check` 题干必须与 `practice`/`transfer` 完全不同（新情境、新动词/名词组合），检查考的是迁移而不是背原题答案。

## 4. 13 项教学要素（`make_section` 自动映射）

1 学习目标=`objective`（≥12 字，具体可观察：“学完能写出…、能区分…”）。
2 通俗中文解释=`explanation`（≥70 字，建议 120–220 字，真正讲明白为什么和怎么做，不写空话）。
3 为什么学=`why`（≥25 字，结合生活/工作里不用它会出什么错）。
4 使用场景=`scenarios`（≥2 条，每条 ≥8 字，具体场景）。
5 使用规则=`rules`（≥2 条，每条 ≥10 字，可操作判断规则；第 1 条会自动作为缺省提示）。
6 双语例句=`examples`（≥3 组 `(en, zh)` 或 `(en, zh, note)`；`zh` 必须含中文翻译；`note` 可写结构拆解）。
7 正误对照=`contrasts`（≥2 组 `(wrong_en, right_en, 中文原因)`，wrong 必须是真实典型错误，不能写正确句冒充 wrong；`why` ≥8 字）。
8 常见错误及原因=`mistakes`（≥2 组 `(错误形式, 原因(≥8字), 避免方法(≥6字))`）。
9 专项练习=`practice`。
10 详细答案解析=每道题的 `explanation`（必填参数，≥15 字且含中文，解释为什么选/填它，并顺带解释为什么常见干扰项不对，不能只写“因为固定搭配”）。
11 举一反三=`transfer`。
12 知识点总结=`summary`（≥25 字，一句口诀/流程总结）。
13 复习与掌握情况=`reviewTip`（≥15 字复习建议；运行时掌握状态由进度服务展示，内容里不承诺“已掌握”）。

## 5. 题型构造函数用法与陷阱

可用导入：`from .schema import make_section, make_gate, q_choice, q_multi, q_tf, q_audio, q_text, q_order, q_free`

- `q_choice(prompt, options, correct, explanation, **kw)`：单选。`options` 为 3–4 个字符串列表（也可以 2 个，但优先 3–4 个干扰项扎实的选项）；`correct` 用 **0 基下标 int** 或字母 `"A"/"B"/"C"/"D"`。建议混用 0/1/2/3 下标，让正确选项均匀分布在 A/B/C/D（每关单选答案为 A 的比例不能超过 60%，校验器强制）。
- `q_multi(prompt, options, correct, explanation, **kw)`：多选，`correct` 为下标列表如 `[0, 2]`（≥2 个正确项），题干明确写“（多选）”。
- `q_tf(prompt, correct_bool, explanation, **kw)`：判断。每小节最多 1–2 道，不要泛滥。
- `q_text(type, prompt, answers, explanation, **kw)`：文本客观题，`type` 只能是：
  - `"fillBlank"`（填空）、`"spelling"`（拼写）、`"posTagging"`（词性识别）、`"constituentAnalysis"`（句子成分分析）
  - `"verbForm"`（动词形式转换）、`"tenseTransform"`（时态转换）、`"sentenceTransform"`（肯定/否定/疑问/句式转换）
  - `"errorCorrection"`（语法改错，答案写改正后的正确部分或正确句子，指令写清楚）、`"translation"`（中英文翻译）
  - `answers` 传一个字符串或等价答案列表（例如 `["主语", "subject"]`、`["checked", "I checked the logs yesterday"]`）。构建器已自动展开 `didn't/did not` 等缩写、弯撇号、句末标点、大小写，你不用再手列。
  - **填空题务必传 `template="完整句子含 ____ 占位"`**（例如 `q_text("fillBlank", "填空：Did she ____ the report?（用 send 的正确形式）", "send", "解析…", template="Did she ____ the report?")`），这样用户只填词或写整句都判对，不会误伤。
- `q_order(prompt, sentence_or_tokens, explanation, **kw)`：单词排序组句。`prompt` **只写中文句意或任务**（例如 `"按中文意思排列英文词块：你昨天检查日志了吗？"`），**绝不要把正确英文答案句原样写进 prompt**。正确顺序字符串会自动拆 token，句末标点附在末词上。若有另一种正确语序（如时间词提前）用 `extra=["Yesterday did you check the logs"]` 传入。
- `q_free(prompt, sample, rubric, explanation, **kw)`：自主造句/自由表达。`rubric` 至少 3 条具体自评标准。这是 **自评对照题**（`gradingMode="selfCheck"`），永不计独立成绩；**每小节最多 1 道**，放在 `transfer` 压轴最佳。
- 通用 kw（所有 `q_*` 都支持）：
  - `key=True`：关键应用题（默认 False）。
  - `key_point="..."`：具体知识点（默认用节标题+topic，建议给更精准的，如 `"did 后接动词原形"`）。
  - `hint="..."`：给线索不给答案的提示（默认取 rules[0]，建议自定义更贴题的提示）。
  - `avoid="..."`：如何避免下次再错（≥8 字）。
  - `wrong={"典型错答": "针对这个错答的具体错因说明"}`：key 自动归一化。把最常见 1–3 个错误写法写进去，反馈会精准命中！
  - `rules=[(r"正则", "命中时的中文诊断"), ...]`：正则作用于小写用户输入，用于通用模式诊断（如 `\bdid\b.*\b\w+ed\b` 匹配任何 `did + 动词过去式`）。
  - `difficulty=1/2/3`、`family="跨小节同技能族ID"`（可选：同一家族用于错题后推荐“换一道同类新题”，例如 G17 的 did 后动词原形族统一 `family="g17-did-base"`；默认同小节即同族）。
- 判分唯一依据：单选/多选看选项集合；文本题只按 `acceptedAnswers` 归一后匹配（除 `freeSentence` 自评）。因此 **客观填空/翻译题如果合理答案很多、无法枚举，请改用单选/多选或把答案范围收窄到明确句式**，避免用户写出语法正确但不在列表里的句子被判错！`translation` 题务必在题干限定句型（如“用一般过去时写”）并提供 2–4 个常见等价写法，同时 `wrong`/`rules` 兜底常见错误。

## 6. 硬性与真实性边界（校验器强制）

- G01–G28（`focus == "foundation"`）所有题目：
  - `requiresAudio=False`，不得用 `audioChoice`；`passage` 必须留空（情境一句话写进 `prompt`）。
  - `prompt` 中 **不得出现**：`听录音`、`听音频`、`听写`、`听完`、`请听`、`录音`、`朗读并`、`跟读`、`口头回答`、`开口说`（校验正则拦截）。G01/G02 练字母与音标用符号识别、大小写匹配、字母顺序、音标书写、发音要领文字描述、单词拼写与发音规则对应，不做听力题。手动播放单词/短例句示范音由 App 按钮提供，不是做题前提。
- G29（阅读）：全部题目 `requiresAudio=False`；全关至少 8 题带非空 `passage`（30–90 词分级英文材料：短句、对话、短文、邮件、需求说明、技术文档节选），考主旨/细节/指代/词义/推理；`passage` 内不要直接写出答案句旁边标注答案。
- G30（听力）：至少 6 道 `q_audio(...)`（`audioId` 默认为 None，`audioScript` 必填英文原文），且 `check` 中至少 6 题是不依赖音频的纯文本题（语音现象知识、连读弱读规则判断、听前策略、文本自测），其余 check 可用 `q_audio`。所有 `audioChoice` 都因音频未交付而在 UI 显示媒体缺口，文本替代练习会标“文本辅助，不计听力证据”。
- G31（口语）：全部 `requiresAudio=False`，`prompt` 不得含“录音”。分段模仿/影子跟读/改述/复述/自由回答的教学价值写进讲解与场景；可做题型用选最佳回应、语调/重音位置文本判断、句型改述、重组句子、书面写出你会怎么说的 `freeSentence`（自评）。不生成发音分数。
- 题干、选项、解析都必须事实正确：音标符号用标准美式 IPA（如 /iː/ 或 /i/ 选定一致并讲明美式常用写法，如 KK 常见 /i/ 与 /ɪ/，若用 IPA 标注说明，保持全关一致并说明对应关系，避免把 /eɪ/ 写成 /e/ 而不解释——推荐明确采用常见美式 IPA 体系 `/i, ɪ, eɪ, ɛ, æ, ɑ, ɔ, oʊ, ʊ, u, ʌ, ə, aɪ, aʊ, ɔɪ/` 并在讲解说明与 KK `/e, o/` 的常见写法差异）。语法题正确答案必须唯一或等价答案收齐，干扰项必须明确错误。
- 教学与题库都是预览草稿，内容里不得写“已通过官方审校”“保证掌握”。

## 7. 自检命令（必须跑到 PASS 再结束）

从仓库根执行（把参数换成你名下的 `gates_*.py` 模块名，不带 `.py`）：

```bash
python3 -m Tools.stage_content.validator gates_xxx gates_yyy
```

若报某个部分模块未直接给出 gate，不用担心：`validator` 只校验各 `gates_*.py` 里 `GATES` 组装好的完整关卡。错误列表会精确到 `Gxx/slug` 和题目 ID，逐条修复后重跑，直到输出 `PASS N gates ([...])`。如果认为校验器本身误拦了合理内容，不要改 `validator.py`，在你的 `AUTHORING` 回复里说明具体报错，主控统一裁决；先用合规写法绕过。

完成后返回简短报告：写了哪些文件、覆盖哪些 gate、每关小节数（必修/拓展）、practice/transfer/check 题数、自检验证输出原文、仍需主控注意的点。

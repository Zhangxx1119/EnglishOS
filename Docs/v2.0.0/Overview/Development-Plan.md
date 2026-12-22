# EnglishOS 2.0 · 开发计划

2026-12-22 · 依据 [Backlog.csv](Backlog.csv) 的 29 项任务与依赖执行，本文件只记录实施路径与约束，不新增任务编号。逐项状态见 [Development-Progress.md](Development-Progress.md)，实测证据见 [Test-Report.md](Test-Report.md)。

## 1　授权边界

| 允许 | 禁止 |
|---|---|
| 在当前分支本地实现、测试、修复 | 推送开发代码、创建发布标签、发布正式版本 |
| 在隔离档案（`ENGLISHOS_DATA_ROOT`）做迁移、导入、恢复、清空与故障注入 | 改写用户真实个人库、覆盖已安装应用 |
| 新增只读内容清单、预览课包与知识地图 | 用 WebView 包装 HTML 原型代替原生实现 |
| 复用现有 Swift / SwiftUI / GRDB / macOS 架构与 5,000 词实现 | 删除原有功能、删除测试、降低验收标准 |

## 2　阶段与实现路径

| 阶段 | 任务 | 实现路径 |
|---|---|---|
| M0 | M0-01…04 | 只读核对分支、schema 与词库范围；用合成旧档案验证备份恢复；跑基线测试与未签名构建，记录已知失败与跳过 |
| M1 | M1-01…05 | `AppPage` 增加 2.0 路由并在 `RootView` 全部映射；侧栏提供七入口与经典入口两组并避免双高亮；`NavMode` 开关可随时切回经典视图；知识地图与课程清单以只读资源加载，未制作内容显示状态而非占位 |
| M2 | M2-01…05 | `UserDatabase` 追加 `v5_eos2_plan_and_evidence` 增量迁移；`V2Planner` 冻结输入后按预算/静默/到期/换题排课并在一个写事务内切换 revision；`V2Session` 统一开题、帮助先落库、幂等提交、断点续接；`BackupService` 覆盖五张新表 |
| M3 | M3-01…05 | U02 九步与静默替代、补充练习、换题族以编辑预览清单进入预览课包；11/53/233 知识地图提供检索与训练入口；未审内容在界面与清单上均标为编辑预览、不可作为正式成绩 |
| M4 | M4-01…04 | `V2Scenes` 三场景两轮只写 `eos2_resume`；学习中心以只读投影呈现历史、错题、收藏笔记、薄弱项、分项能力与复习队列；`V2Teacher` 离线讲解始终可用 |
| M5 | M5-01…03 | AI 讲解独立开关、发送个人文本独立授权、答案泄露校验与失败回退；模型不可用时只使用本地教学资源，不写成绩 |
| M6 | M6-01…03 | 隔离档案升级与回退演练、目标机矩阵、未签名 Release 构建、核心页面走查与截图 |

## 3　数据与一致性约束

1. 计划、步骤、作答索引与曝光记录只写入个人库的新增表；成绩仍由 `LearningService` / `Week1Service` / `VocabularyService` 写入，2.0 不产生第二套成绩。
2. 开始作答时钉住内容代、题目版本、题族与作答号；续接复用未提交记录，不重新开题。
3. 展示原文、译文、板书、范句与重播音频前先落库帮助事件；写入失败不展示答案。
4. 同一作答号重复提交返回同一回执；同号不同内容返回冲突并呈现已有结果。
5. 自评、跟读、查看答案后的答对不计入独立掌握；场景与教师讲解不写成绩。
6. `eos2_attempt_link` 只保存索引信息，删除或争议重算后按原服务有效回执重建。

## 4　验证命令

```bash
swift test --package-path .
python3 Docs/v2.0.0/Overview/migration-test.py Sources/EnglishOSCore/UserDatabase.swift
node Docs/v2.0.0/Overview/prototype-test.cjs
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$(mktemp -d)" -destination 'platform=macOS,arch=arm64' \
  ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates \
  CODE_SIGNING_ALLOWED=NO build
```

隔离档案走查使用 `ENGLISHOS_DATA_ROOT=<临时目录>` 启动单独构建的客户端，不触碰已安装应用与真实个人库。

## 5　本轮不纳入

- 233 个知识点的完整教材制作与语言审校（仅 U02 示范课以编辑预览提供）。
- 真人录音、专业配音与独立语言审校。
- 正式签名、分发、版本发布与远端推送。

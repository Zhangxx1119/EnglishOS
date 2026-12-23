---
name: EnglishOS 原生步骤 作答事务 正式成绩 断点口径
description: 核对 EnglishOS 预览步骤 是否计入 正式掌握 或生成复习;排查 EnglishOS 作答回执 步骤索引 暴露记录 和断点续接
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: EnglishOS 原生学习, 统一作答回执, 正式掌握证据, 草稿断点续接, 复习证据重算
---

EnglishOS 2.0 复用 `LearningService` 的 `learning_record` 写成绩，不在 `eos2_*` 表存第二份分数。`eos2_plan` 记录日计划和修订，`eos2_step` 记录步骤以及作答号。提交在一个写事务内完成评估、已有的正式证据更新、`eos2_attempt_link` 补链、相关步骤完结、答案暴露和本次断点清理；失败保留待提交作答和草稿。旧回执缺索引时按已存回执补链，不重新评分；同一作答号重放不清理下一次练习的草稿。

编辑预览的 `demo`、`selfCheck` 均为 `formal=0`，不写掌握度；客观题按规则可为独立、辅助或待复练，自评、跳过和设备异常为未评估，跟读、录音和模型讲解不算正式证据。判定与任务完成应分开显示；正式记录异议后保留原判定，按其余有效证据重算掌握和自动复习，删除或异议不撤销已见答案。

`eos2_exposure` 按题族、变体组与事件去重；`eos2_resume` 分别保存路由锚和按作答号划分的草稿，保存选项、词块、文本、听完状态及帮助，不保存录音。验证时只查询独立沙盒的 `english_user.db`，不改真实档案。

## 来源
- EnglishOS 2.0 启动审计与知识地图及 v5 迁移预览课包构建
- EnglishOSCore 的 V2Session、LearningService 与隔离故障注入回归

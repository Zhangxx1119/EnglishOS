---
name: EnglishOS 职场英语 74 词个人词表与真实导入
description: 继续为用户扩充或调整 EnglishOS 个人词表时使用;核对用户词书导入结果与备份位置时使用;安排每日单词学习计划或导入新词表时使用
metadata:
  type: project
  category: project_introduction
  source: user
  keywords: EnglishOS, 个人词表, wordlists, 职场英语74词, 真实导入
---

2026-12-19 为 EnglishOS 用户（后端研发 + 跨境电商/招商业务，B1–B2 过渡）整理并导入个人词表：
- 词表文件：/Users/xuexin/Documents/study/project/EnglishOS/wordlists/EnglishOS-职场英语-后端与跨境业务-74词.csv（说明见同目录 README.md，~/Downloads 有同内容副本）。共 74 词、4 主题：协作与会议 15、需求与项目推进 15、研发与稳定性 21、跨境招商与增长 23，全部避开当时 208 个教材词条；字段 word,phonetic,meaning,example,translation,pos。
- 导入过程：先退出旧版应用并用 sqlite3 .backup 备份真实用户库到 backups/pre-wordbook-import-20261219/english_user.db（schema v1，3 条学习记录）；用 DerivedData Release 新构建启动正式应用（同 bundle id），自动迁移用户库到 schema v2；在「记单词→导入词表」选择 Downloads 中的 CSV，预览显示 74 可导入、0 跳过，确认后提示「已导入 74 个新词」。
- 结果：user_word=74 条（source=import，无空值、无重复），word_study_attempt=0；原 3 条 learning_record、每日统计与断点偏好保留未改动。应用保持运行并停留在记单词页，每日新词额度 10，预计 8 天学完第一轮。

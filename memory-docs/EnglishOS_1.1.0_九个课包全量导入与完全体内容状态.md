---
name: EnglishOS 1.1.0 九个课包全量导入与完全体内容状态
description: 核对 EnglishOS 已安装课包与完全体内容状态时使用;继续导入或制作剩余 B09 至 B28 主题课包时使用
metadata:
  type: project
  category: project_introduction
  source: user
  keywords: EnglishOS, B15, 完全体, 全量导入
---

2026-12-19 按用户「完全体」要求把全部可用的 1.1.0 课包导入正式 EnglishOS：
- 导入前用 sqlite3 .backup 把真实用户库备份到 backups/pre-curriculum-import-20261219/english_user.db（schema v2，3 条学习记录、74 条 user_word）。
- 9 个课包从 /private/tmp/EnglishOS-Review-1.1.0/EnglishOS-Review-1.1.0/Packs 复制到 ~/Downloads/EnglishOS-Packs-1.1.0；在正式应用「资源中心→导入本地资源包（可多选）」全选 9 个文件一次导入，提示「已安装并激活 B01 第 2 代、B02 第 1 代…B15 第 1 代」。
- 结果：B01 1.1.0 第 2 代为当前活动，B01 1.0.0 第 1 代保留为上一完整版本可回退；B02–B08、B15 均为 1.1.0 第 1 代活动。内容库统计：9 主题、63 课时（54 核心课 + 9 综合任务）、313 道正式题、3 道归档题（仅在 B02，按旧 ID 可读、普通列表隐藏）、208 张词卡、701 段音频。用户库 schema v2 的 3 条 learning_record、74 条 user_word 与断点偏好均保留。
- 剩余：B09–B14、B16–B28 共 19 个主题暂无课包，仅目录占位，无法导入；Tools/out/B02-拼读体验包.eospack 为旧演示包，未导入。资源页显示已安装 9/28 个主题、已装资源占用 57.3 MB。

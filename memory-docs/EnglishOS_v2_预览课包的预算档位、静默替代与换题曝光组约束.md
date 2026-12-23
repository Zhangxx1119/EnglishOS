---
name: EnglishOS v2 预览课包的预算档位、静默替代与换题曝光组约束
description: ""
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: 静默替代, variantGroup, 预算档位, 换题曝光组, 多课次
---

EnglishOS v2 预览课包（现为 U01–U08 八课 120 步编辑预览，U02 默认）的生成与运行受四重结构化约束：1) 预算档位（budgets）：清单定义 5/15/30/60 分钟四档预算，每档对应一组必须包含的步骤（各课分别为 1/2/4/9 步；如 30 分钟档含 s01/s04/s06/s08 等），应用侧据此动态裁剪学习计划；2) 静默替代（silentSubstitutes）：当某步骤因内容缺失或条件不满足而无法执行时，清单指定其静默替代项（如 u02.s06 → u02.r01、u03.s06 → u03.r01），确保学习流不中断；3) 换题曝光组（variantGroup）：为防止用户反复看到同一变体题目，换题（如 u02.x04/u02.x05、u03.x04）必须被分配到与主步骤不同的 variantGroup（如 u02.transfer vs u02.teaching），否则同族曝光过滤机制会将换题一并过滤；4) 排课来源去重与计划复用：V2Planner 在预算切换时归档旧计划并生成新 revision，步骤来源分正课、同族换题（variant）与补充练习（supplement）三类，同一材料来源在单个计划内只允许出现一次——补充练习须跳过已被同族换题占用的来源；rulesVersion 现为 eos2.plan/2（默认 U02 规则串 "eos2.plan/2|speak=0|listen=0"，其他课追加 "|lesson=<lessonID>"），同日内只有预算、安静/听音频开关与 rulesVersion 全部一致时才复用既有计划，切换课次或静音条件会重排新 revision。前三项约束写入 v2_preview_manifest.json 清单而非硬编码在应用逻辑中，确保课包内容与客户端行为解耦；第四项是应用侧排课不变量。

## 来源
- EnglishOS 2.0 预览课包生成器与学习库 v5 迁移构建
- EnglishOS 2.0 启动审计与知识地图及 v5 迁移预览课包构建
- EnglishOS 课程教材继续完善（多课次，2026-12-23）

---
name: EnglishOS v2 八课多课次编辑预览教材与课次切换
description: ""
metadata:
  type: project
  category: project_architecture
  source: auto
  keywords: v2_lesson, 120 步, 课次切换
---

EnglishOS 2.0 预览教材已扩为八单元多课次编辑预览：U01、U02、U03–U08 共 8 课 120 步，每课 15 步（9 个核心步骤 s01–s09、1 个静默替代 r01、5 个补充 x01–x05），含听辨/阅读/写作/口语步骤、每课 4 个知识点、换题与四档预算。全部保持 status=editorial-preview、reviewStatus=needs-review、evidencePolicy 仅 demo/selfCheck，formal=0，只作练习，未审校、无许可复核、无正式检查题。

预览清单 schema 为 englishos.v2-preview/2，新增 lessons 数组，顺序 [U02, U01, U03, U04, U05, U06, U07, U08]，顶层保留 U02 的 lesson/variants/budgets/silentSubstitutes 以兼容旧单课清单和知识地图（allSteps 前 15 项仍为 U02）。U02 音频 ID 保留 a.eos2.lineNN/teach{i+1}，其他课音频为 a.eos2.{stepKey} 与教学音频 a.eos2.teach.{unit}.{i+1}。

V2Curriculum 支持 lessonByID、lesson(forUnit:)、steps(forBudget:lessonID:)、variant/silent 合并映射；V2Planner.plan 支持 lessonID 参数，未知课次抛 unknownLesson。rulesVersion 为 eos2.plan/2；默认 U02 规则串保持 "eos2.plan/2|speak=0|listen=0"，其他课追加 "|lesson=<lessonID>"。同日切换课次会归档旧 active plan 并递增 revision，切回默认课可复用原计划；每课变体与静默映射按 stepKey 唯一隔离。

AppStore 新增 v2LessonID 与偏好键 v2_lesson；今日页、课程单元页、专项训练、学习中心、教师页均跟随当前课次动态显示。预览课包版本升至 0.2.0，contentVersionId 保持 cv.eos2.preview.0.1.0，不清空 U02 草稿/断点，未新增数据库迁移。

本轮验证（2026-12-23）：核心 125 项 0 失败 0 跳过、build_v2_preview_pack.py --check 一致、migration-test PASS、prototype 46 项 PASS、未签名 arm64 Release 编译成功。新增多课次隔离界面走查未完成：隔离 QA 副本启动后停在 dyld_start 并被 launchd 终止，未出现窗口或可访问性树；该阶段未推送、未发版。

随后随本机正式版 2.0.0（3）发布并替换启动（2026-12-23）：全量核心 133 项 0 失败 0 跳过（补齐两个课包目录）、签名 arm64 Release 与安装包校验通过。启动后内置 `EOS2-PREVIEW` 0.2.0 第 2 代成为 active，真实库 `learning_record=3`、`user_word=74` 与备份逐行一致，`eos2_plan` 旧 `eos2.2026-12-23.r1` 归档并生成 `r2`；多课次界面仍未逐页人工走查，真实库未做笔记写入或破坏性操作。

## 来源
- EnglishOS 课程教材继续完善交付记录（2026-12-23）
- Tools/v2_preview_content.py、Tools/build_v2_preview_pack.py、V2Curriculum、V2Planner、V2Tests

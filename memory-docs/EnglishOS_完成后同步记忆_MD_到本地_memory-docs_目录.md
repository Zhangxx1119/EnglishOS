---
name: EnglishOS 完成后同步记忆 MD 到本地 memory-docs 目录
description: 每次完成 EnglishOS 开发或验证任务后更新记忆文档;整理 Qoder 项目记忆 MD 到本地 memory-docs 目录时使用
metadata:
  type: project
  category: process_specification
  source: user
  keywords: memory-docs, 记忆MD文档, 本地目录同步
---

用户于 2026-12-19 要求：每次完成任务（开发、修复、验证、集成等）后，把对应的记忆 MD 文档更新到本地新建的文件夹 `/Users/xuexin/Documents/study/project/EnglishOS/memory-docs/`。
- 每次完成后新增或更新本次任务对应主题的 MD，内容包含改动摘要、关键文件与命令、验证结果和未验证事项。
- 用 UpdateMemory 更新 Qoder 项目记忆后，把相关的 EnglishOS 记忆 MD 从 `~/.qoder/projects/-Users-xuexin-Documents-study/memory/` 同步复制到 `memory-docs`，并维护目录索引 README.md。
- 本地目录保留可读副本，不要只把记忆留在 Qoder 内部目录。

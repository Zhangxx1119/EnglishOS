---
name: EnglishOS 本机 AI 的 Ollama 兼容回环适配器契约
description: 调整 EnglishOS 本机 AI 适配与探测逻辑;验证 EnglishOS 课堂反馈增强链路;排查本机模型未就绪时的回退行为
metadata:
  type: project
  category: project_tech_stack
  source: auto
  keywords: Ollama 兼容适配器, 回环地址端点, 本机模型探测, 内置课堂回退
---

EnglishOS 的本机 AI 能力通过 Ollama 兼容适配器接入，默认回环地址端点是 127.0.0.1:11434，可在模型与权限页高级设置里改写并保存。本机模型探测走 GET /api/tags 并读取返回的 models 列表，探测成功后该页把本机 AI 标为模型已在本机就绪并逐项刷新能力状态；探测不到服务时课堂走内置课堂回退，仅使用内置规则与板书。课堂反馈建议响应走 POST /api/chat，要求响应体 message.content 本身是一段 JSON，字段含 action（如 next、simplify）、feedback、example 与 needsConfirmation。该适配器需在高级设置里显式启用，严格仅本机模式下默认不启用外部进程，启用后也只连回环地址；开关、端点与最近一次探测结果持久化在个人库 preference 表的 ollama_enabled、ollama_endpoint、ollama_last_probe 键。由于契约只有这两个 HTTP 接口，可用本机模拟服务完整验证链路而无需真实模型权重。

## 来源
- EnglishOS 全功能实机走查问题排查与本机 AI 回环验证

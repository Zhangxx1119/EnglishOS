---
name: EnglishOS 联网 AI 服务配置与模型可用前提
description: 为 EnglishOS 配置联网 AI 在线服务;排查在线反馈为空或回退内置提示;验证恢复或清空后外部服务状态
metadata:
  type: project
  category: project_environment_configuration
  source: auto
  keywords: online_key_present
---

EnglishOS 的联网 AI 模式在本机实测可用的外部服务为智谱开放平台兼容接口：服务地址 https://open.bigmodel.cn/api/paas/v4、模型选 glm-5.4（非推理模型），提交课堂回答后数秒内返回应用可校验的反馈 JSON，界面先显示「老师正在整理反馈…」再显示「在线老师补充」，规则判定不被改写。推理型 glm-5.3-flash 不适用：在小 max_tokens 下会把额度全部消耗在 reasoning_content 上导致 content 为空，应用校验失败并自动回退内置反馈。密钥经界面填入后只存系统钥匙串（service com.xuexin.EnglishOS），不落偏好表、不入仓库与日志；能力检查只读 preference 的 online_key_present 标志，仅真正发起在线请求时才读钥匙串，以免测试或重建签名进程卡在系统授权弹窗。恢复备份与清空个人数据会删除该密钥并把 mode、only_local、ollama_enabled、online_key_present 一并重置，重测在线链路需重新填写配置与逐项授权。单次调用在 usage_record 中由 reserved 结算为 settled，费用按配置单价估算。

## 来源
- EnglishOS 全功能实机走查问题修复复测与真机真人级验证

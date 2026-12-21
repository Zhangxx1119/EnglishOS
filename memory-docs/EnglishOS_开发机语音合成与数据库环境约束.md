---
name: EnglishOS 开发机语音合成与数据库环境约束
description: 实现 macOS 应用的英文语音素材生成;选择本机音频转换与全文检索方案;评估本地大模型服务可用性
metadata:
  type: project
  category: project_environment_configuration
  source: auto
  keywords: say 语音合成, afconvert 音频转换, ffmpeg 未安装, ollama 未安装, 可用英文音色
---

当前开发机（macOS 27.2.1，arm64，Xcode 27.2，Swift 6.4.2）为 EnglishOS 等 Swift 应用提供的语音与数据环境前提如下。say 语音合成可直接产出英文语音素材：`say -v Samantha -r 170 -o out.aiff "文本"` 生成 22050Hz 单声道 16-bit AIFF，再配合系统自带 afconvert 音频转换工具做格式转换；该路线不依赖 ffmpeg，而本机 ffmpeg 未安装。可用英文音色含 Samantha（en_US）、Daniel（en_GB）、Karen（en_AU）、Moira（en_IE）、Tessa（en_ZA），同名音色另有 zh_CN 中文读法。系统自带 sqlite3 为 3.54.0 且编译选项启用 ENABLE_FTS5，可支撑全文检索表。本机 ollama 未安装且 127.0.0.1:11434 无服务，依赖本地大模型的能力需改走远端接口或提供降级路径。

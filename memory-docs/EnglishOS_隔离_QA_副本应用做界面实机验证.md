---
name: EnglishOS 隔离 QA 副本应用做界面实机验证
description: 验证 EnglishOS 界面改动但不碰真实数据;为沙盒应用另建隔离容器做冒烟或核对本机正式版签名权限;用环境变量启动隔离数据目录做走查
metadata:
  type: project
  category: project_engineering_configuration
  source: auto
  keywords: 只读核对, 隔离 QA 副本, bundle id 覆盖, CUA 单次点击
---

EnglishOS 界面实机验证三条隔离路径均不得碰真实库与凭据：
1) 构建期覆盖 PRODUCT_BUNDLE_IDENTIFIER（勿同时覆盖 PRODUCT_NAME，否则 Multiple commands produce 报 exit 65）配独立 derivedDataPath，Xcode 默认本地 ad-hoc 签名产物自动生成独立沙盒容器（最稳）。本轮双 QA bundle 为 com.xuexin.EnglishOS.stageqa231 与 com.xuexin.EnglishOS.stageqasl6fresh，容器内 english_user.db 可只读取证。
2) ENGLISHOS_DATA_ROOT 对带 App Sandbox 的 ad-hoc 包会被忽略写回原容器，仅对 CODE_SIGNING_ALLOWED=NO 构建产物有效。
3) 拷贝后手工 codesign 重签在 macOS 27.2 本机 0 开发者证书时卡 _dyld_start（amfid Code=-423），禁用。
CUA 操作铁律：连接用唯一 bundle id 或完整 QA .app 路径，绝不按显示名 EnglishOS 连接；每次点击前取新 getAXState({emit:false, disableDiffing:true})；只点一次、抛错只取新 state 不重试；禁重试盲点封装与传 -1 下标；中文正则后不用 \b；输入用 setValue 禁 paste；菜单打开与 Pick 放同一 cell 内（跨 cell 菜单失焦关闭）；禁 AppleScript/CGEvent；系统 .confirmationDialog 不稳改应用内卡片或 .sheet；NSOpenPanel 不截图不记私人文件名；绝不点系统麦克风「允许」或「清空个人数据」；QA 退出用 ps 核实 PID 与路径后 kill -TERM（禁 killall/pkill）。
正式版发布核对（2026-12-24 实测 2.1.0 (4)）：xcodebuild Release 默认 ad-hoc + hardened runtime 签名，entitlements 为 app-sandbox、network.client、files.user-selected.read-write、device.audio-input 4 项无 get-task-allow；替换前备份旧 app（ditto 副本与 mv 原包）、整份 Application Support、旧 zip 与 before.sqlite（WAL 快照 mode=ro 会因建 -shm 失败，改用 immutable=1 只读核验 integrity_check=ok 与基线行数一致）；ditto 安装不手工重签，启动后 mode=ro 只读核对真实库 integrity_check=ok 与原 38 表行数，zip 放 gitignored build/ 不入库。
2026-12-24 SL-7 补充两条实测经验：
4) 替换正式版时的基线时序：先用 ps 精确匹配二进制路径并 kill -TERM 旧进程、确认完全退出后，再对静止库用 mode=ro 采集基线表行数，随后 .backup 生成 before.sqlite 并用 immutable=1（路径做 URL quote）核对 integrity_check 与行数差异——这样基线与 before.sqlite 处于同一静止状态，避免运行中 WAL 写入时间差误报；每轮新建独立 mktemp -d 回滚目录（如 EnglishOS-2.1.0-b5-rollback.XXXXXX），保留历史回滚目录不覆盖。构建新 Release 用全新 mktemp -d 的 -derivedDataPath，绝不覆盖正在运行的项目 DerivedData，也不在 swift test 运行时并发跑 xcodebuild。
5) Qoder MCP 全部断开时的降级纪律：当 MCP 服务全部断开（No MCP servers are connected right now）导致 node_repl、Computer Use 或记忆工具不可用时，严禁用 AppleScript/osascript/JXA/CGEvent 绕过做界面点击；界面走查必须如实标「未运行（环境限制）」、不拿旧版截图冒充新版，验证改用全量 swift test、离线脚本、静态内容审计、构建验签与真实库只读核对。记忆工具不可用时只更新本地既有 source:auto MD 与 MEMORY.md（不新建 source:auto、不改 source:user）以及 git 跟踪的 memory-docs/，并如实说明云端未写入。

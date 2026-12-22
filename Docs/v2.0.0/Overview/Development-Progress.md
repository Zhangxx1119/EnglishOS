# EnglishOS 2.0 · 交接进度

2026-12-22　根据交互稿完成 2.0 原生界面与流程调整，生成并安装本机正式版 2.0.0（2）。旧应用和学习档案已备份，原学习库通过应用既有迁移升级，不分发个人资料。任务状态见 [Backlog.csv](Backlog.csv)，实测记录见 [Test-Report.md](Test-Report.md)，遗留项见 [Pending-Issues.md](Pending-Issues.md)。

## 按交互稿重做

以已经推送的 `078771b` 为基线，按批准的 HTML 原型重排原生界面，不嵌入网页。首页使用原插画、双栏布局与进度环；七个入口分别对应课程、专项、场景、教师、学习中心与设置等界面，经典功能继续由设置和菜单进入。预算调整、单项快练、专注课堂、起点建议和课后小结已接入；录音提供本页回听和静默改写，实际麦克风授权与回放仍待实测。

快速练习和今日计划采用不同作答号及草稿；组句顺序与音频是否播完可恢复，旧断点仍可读。界面调整未新增迁移；正式版沿用已有 schema 5 迁移，课包版本未变。

## 原生 2.0 首轮交付（基线）

| 范围 | 实现 | 证据 |
|---|---|---|
| 2.0 核心 | 清单与知识地图、排课、作答协调、场景、教师讲解、只读进度投影 | `Sources/EnglishOSCore/V2*.swift` 与 `Tests/EnglishOSCoreTests/V2Tests.swift` |
| 2.0 界面 | 七入口导航、十个 2.0 页面路由、步骤作答现场与内容状态条 | `App/V2*.swift`、`App/AppStore+V2.swift`，截图见 [screenshots](screenshots/) |
| 数据 | 个人库 schema 4 → 5，新增五张 `eos2_*` 表；备份、恢复与清空已覆盖 | [数据库设计](Database-Design.md)、`V2Tests` 升级与备份往返用例 |
| 启动 | 引擎与课包后台构造，首窗先显示准备状态，失败可重试 | `App/EnglishOSApp.swift` |
| 教材 | U02 九步、静默替代、补充与换题以编辑预览课包安装 | `App/Resources/V2Preview.eospack`、`v2_preview_manifest.json` |
| 修复 | 首启根页面、预算文案、同一计划重复排题 | [变更记录](ChangeLog.md) 本轮修复 |

## 本轮未完成

- 教材未审校，全部 2.0 步骤只能作为练习，不产生正式成绩，也没有正式检查题。
- 播放已在隔离档案验证；录音授权、拒绝、新录与回放、设备打断仍待硬件实测。
- 争议重算、多轮追问与 VoiceOver 实测未补齐；起点建议只用于选练习，不生成能力等级。
- 未接入可用模型服务，真实模型调用未验证；AI 讲解当前只有离线教学资源。
- 真人试学、降级隔离演练与发布决策未做。发布、推送与覆盖已安装应用不在本轮授权内。

## 复验命令

```bash
# 核心全量测试；补齐两个目录后不再有跳过项
export ENGLISHOS_5000_DIR="$PWD/Tools/out/handoff-5000"
export ENGLISHOS_PACK_DIR="$PWD/Tools/out/handoff-5000/base"
swift test --package-path .

# 结构与原型预演
python3 Docs/v2.0.0/Overview/migration-test.py Sources/EnglishOSCore/UserDatabase.swift
node Docs/v2.0.0/Overview/prototype-test.cjs

# 未签名 Release，仅验证编译
review_build="$(mktemp -d)"
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$review_build" -destination 'platform=macOS,arch=arm64' \
  ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates \
  CODE_SIGNING_ALLOWED=NO build
```

隔离档案走查使用单独签名的构建，bundle id 为 `com.xuexin.EnglishOS.walkthrough`，数据落在自己的沙盒容器内，不触碰真实个人库。

## 继承的风险

依据 [v1.2.3 遗留项](../../v1.2.3/Vocabulary/Pending-Issues.md) 分派。历史测试不代替本轮验证。

| 原问题 | 承接任务 | 本轮结果 |
|---|---|---|
| Q1、Q8 真实库升级与签名 | M0-03、M6-01、M6-03 | 仅在隔离档案演练；真实库替换、正式签名和分发不在授权内 |
| Q2 断网实播 | M3-02、M6-02 | 断网零外发已实测；实际听审与设备打断未测 |
| Q3、Q9 教材审校 | M1-02、M3-01、M5-03 | 内容保持编辑预览与未审校标记，未自动发布 |
| Q4 首启激活 | M1-05、M6-02 | 已改为后台构造与可见准备态，实测首窗可响应 |
| Q5 旧界面回归 | M1-04、M4-04 | 经典入口与页面保留；词书、笔记与五档计划未逐项回归 |
| Q6 搜索与内存 | M0-04、M6-02 | 检索基准已记录；内存峰值未单独测量 |
| Q7 媒体损坏与空间不足 | M2-05、M6-01 | 损坏备份拒绝恢复已有用例；媒体损坏与空间不足未注入 |

## 续作规则

每个里程碑结束后更新 Backlog.csv 的状态，在此按任务号追加实现路径、测试命令及实测结果、剩余风险和下一项。切换会话先核对代码与最近一次记录。遇到阻塞时继续执行不依赖它的任务，未运行不得记为完成。

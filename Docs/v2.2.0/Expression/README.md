# 表达主线 · 试学版

基线 `83a021d`。未改应用版本，未发布。目标：第一次打开时不选教材就能写出一句话。

## 设计与开发进度

1. 已实现：新版导航进入今日学习。首课“我很忙”，能用 I am 说自己的状态。最近未完成课优先，否则按顺序推荐第一节未完成课。切换经典视图仍尊重旧偏好。旧教材、原计划、原阶段路线和音标选修放在学习资料，保留原入口对应的数据。
2. 已实现：[第一阶段教材](../../../Sources/EnglishOSCore/ExpressionLessons.swift) 17 课，54 道短答和 17 次自由写作。1–6 状态与人称，7–9 身份与归属，10–11 地点和时间，12–14 否定和提问，15–17 结构、自我介绍和回顾。句子先于术语，示范音调用本机语音，打字即可完成。最后一课是预览练习，不是正式评测。
3. 已接线：[后续路线](../../../Sources/EnglishOSCore/ExpressionCourse.swift) 第 2–15 阶段重新排列原 G07 和 G09–32 的 135 个必修小节，复用原讲义、练习、进度判定与笔记。旧 G01–06 和 G08 仍可查阅。后续课程尚未逐课重写或审校，原 G30 音频缺口仍在。
4. 下一步：先试学 1–3 课，记录学员在哪个词、哪一步卡住，再决定是否按同样结构重写第二阶段。原正式评估规则不变。

## 个人数据与回退

第一阶段使用个人库已有 preference 表的 `expression.journal.v1`，Codable 字典按稳定英文 lesson ID 隔离，记录答题位置、输入、最近一次成稿、完成日期、待巩固题和复习日期。题目序号是此版本的持久化标识，改题序须先迁移。错误或越界记录提示恢复，不自动清空。笔记复用 lesson 类型与 `expression.` 前缀。没有修改 schema、旧计划、旧复习日或五档词书。旧版忽略新进度键。仅在隔离档案验证旧备份还原后再考虑发布。

完成不等于掌握。固定题接受列出的变体与常用缩写；未匹配时提供参考写法，不作开放式判分。自由写作只保留自评对照。出错次日复习，首次顺利完成后第 3 天复习，后续无提示回忆间隔 7、14、30 天。练习记录不写正式能力表。第一阶段不纳入原教材预算和正式评测。

## 验收记录

| 编号 | 操作与预期 | 当前结果 |
|---|---|---|
| E01 | 顺序作答全 17 课，写作对照前不完成，重复完成无额外计数 | 独立 Swift 6.1 XCTest 通过 |
| E02 | 换题、错答、恢复、重答，辅助重写和到期前重做均不能移除错题或延长间隔 | 独立 XCTest 通过 |
| E02a | 两道未提交的草稿切换后序列化，完成第三题再按题恢复原文 | 独立 XCTest 通过 |
| E03 | 记录编码解码、课程断点、越界拒绝 | 独立 XCTest 通过，非实际库恢复 |
| E04 | 读取实际资源，后续 14 阶段均非空，选定小节无重复遗漏 | 独立 XCTest 通过 |
| E05 | 旧教材校验和 App Swift 文件语法解析 | 通过，未做 SwiftUI 类型检查 |
| E06 | 全量 swift test、Release 构建、真机交互 | Linux 上完整包缺 AVFoundation；构建与交互未运行 |

## Mac 验证

在项目根目录执行；使用全新的数据目录，不覆盖个人安装。完整课包用例另按根目录 README 准备 ENGLISHOS_PACK_DIR。

```bash
set -e
review_build="$(mktemp -d)"
export ENGLISHOS_DATA_ROOT="$review_build/profile"
swift test --package-path .
xcodebuild -project EnglishOS.xcodeproj -scheme EnglishOS -configuration Release \
  -derivedDataPath "$review_build/build" -destination 'platform=macOS,arch=arm64' \
  ARCHS=arm64 -disableAutomaticPackageResolution -skipPackageUpdates CODE_SIGNING_ALLOWED=NO build
"$review_build/build/Build/Products/Release/EnglishOS.app/Contents/MacOS/EnglishOS"
```

验证初始首页、开课、静音学习、可选示范音、I tired 错因、退出后同目录重启恢复草稿、换题、笔记检索、自评后下一课、错题复习、课程跨阶段顺序、经典视图和旧计划返回。另用有历史记录的隔离副本核对旧课断点、笔记、复习日期和备份还原。检查 1024×700、大字、深浅色与 VoiceOver。不得把以上待测内容写成已通过。

## Mac 合并验证补录（2026-12-24，分支 `feature/expression-course`）

在 macOS（Darwin 27.2.0，arm64）基于 `origin/main`（`83a021d`）worktree 合并 ZIP 源码后实测。应用版本沿用 `2.1.0 (5)`、`clientVersion` 与内容版本未改；个人库 schema 6 未变。预览冒烟使用构建期覆盖 `PRODUCT_BUNDLE_IDENTIFIER=com.xuexin.EnglishOS.sl22preview`（未覆盖 `PRODUCT_NAME`）的独立签名包，容器独立于正式版 `com.xuexin.EnglishOS`。

| 编号 | 操作与输入 | 期望 | 实测 | 结果 | 证据 |
|---|---|---|---|---|---|
| M01 | 核对 `Package.swift`、`project.pbxproj` 与 4 个新增 Swift 文件 | 无需改资源清单即可编译，新增文件进入正确编译目标 | `Package.swift` 与 `project.pbxproj` 相对 `83a021d` 零改动；`App/` 为 `PBXFileSystemSynchronizedRootGroup` 自动纳入两个视图文件，`Sources/EnglishOSCore` 自动纳入两个核心文件；内置 `Vendor/GRDB.swift` 依赖未变 | 通过 | `xcodebuild` 日志 `SwiftCompile` 同时含 `ExpressionCourse.swift`、`ExpressionLessons.swift`（EnglishOSCore）与 `ExpressionPlayer.swift`、`GuidedView.swift`（EnglishOS） |
| M02 | 全新 `derivedDataPath` 执行 AGENTS.md 未签名 Release `xcodebuild`（`CODE_SIGNING_ALLOWED=NO`） | exit 0，`BUILD SUCCEEDED` | exit 0，`BUILD SUCCEEDED`，未改任何源码即通过 SwiftUI 类型检查与链接 | 通过 | `/tmp/eos22-xcodebuild-unsigned.log` |
| M03 | 隔离签名预览 Release 构建并核对签名与权限 | 默认 ad-hoc + hardened runtime 验签通过，4 项 entitlements、无 `get-task-allow` | exit 0；`codesign --verify --deep --strict` 通过；bundle id `com.xuexin.EnglishOS.sl22preview`；entitlements 恰为 app-sandbox、device.audio-input、files.user-selected.read-write、network.client 4 项，无 `get-task-allow` | 通过 | `/tmp/eos22-xcodebuild-preview.log` 与 `codesign` 输出 |
| M04 | `ENGLISHOS_PACK_DIR` + `ENGLISHOS_5000_DIR` 就绪下 `swift test --package-path .` | 全量核心测试含新增课程测试全部执行且 0 失败 | 178 项执行、0 失败、0 跳过（`ExpressionCourseTests` 5 项覆盖 E01–E04 全部通过；较 `83a021d` 的 173 项净增 5 项） | 通过 | `/tmp/eos22-swift-test.log` |
| M05 | 不设环境变量裸跑 `swift test --package-path .` | 无环境门控失败 | 178 项执行、4 项既有环境门控跳过（5000 词全量升级 1、九包首周音频 1 等）、0 失败 | 通过 | `/tmp/eos22-swift-test-bare.log` |
| M06 | `python3 Tools/verify_curriculum.py --packs "$ENGLISHOS_PACK_DIR"` | 真实课包离线校验通过 | 9 个 1.1.0 包（B01–B08/B15）published/audio/SQLite 全部 ok，`New` 包统计正常 | 通过 | 终端输出 exit 0 |
| M07 | CUA 在隔离预览包走查首页、我的课程、首课作答与复习、学习资料 | 新首页与新侧栏生效；17 课与后续 14 阶段可见；错因反馈、重答判对、错题页待巩固、音标选修与原教材入口可用 | 侧栏 8 项为新文案与 `sidebar.v2.*` ID；首屏推荐第 01 课「我很忙」；「我的课程」列出 01–17 课与 02–15 阶段；首课输入 `I tired` 显示「tired 说明状态，不是动作。I 和 tired 之间需要 am，不用 do。」与「参考写法：am」，重答 `am` 显示「写对了」；「复习与错题」出现「我很忙 · 待巩固 1 题」及原课程复习/错题入口；「学习资料」含美式音标（选修）、自然拼读（选修）、基础 300 词、离线词典和原学习计划/系统课程/阶段学习/专项训练/场景实战；最后回到首页显示「继续学习」 | 通过 | 截图 `01-home`、`02-course`、`03-wrong-feedback`、`04-review`、`05-library`、`06-home-final`（`/tmp/eos22-preview-shots/`，关键图已逐张目视核对） |
| M08 | `mode=ro` + `.backup` 快照核对隔离库与正式库 schema 及键值 | schema 与迁移记录不变；正式库无新增键且未被运行触碰 | 两库均 44 张表、`grdb_migrations` 6 行完全一致、`integrity_check=ok`；隔离库 `expression.journal.v1` 1 条，正式库 0 条且 `english_user.db` mtime 保持 `2026-12-24 10:40:40`（正式版进程全程未启动） | 通过 | 临时快照查询输出与 `stat` |
| M09 | 下列剩余界面与数据兼容项：退出重启恢复草稿 UI 复验、UI 换题与笔记检索、跨阶段逐节走完、经典视图切换 UI、有历史记录隔离副本旧课断点/复习日/备份还原、1024×700 窄窗、大字、深浅色、VoiceOver、音标示范音发声主观试听 | 按上文「Mac 验证」清单逐项实测 | 未在界面层执行（其中换题、草稿序列化、错题调度等核心规则已由 `ExpressionCourseTests` 单测覆盖；未播放示范音主观试听以免打扰） | 未运行 | 本条记录即边界说明；原 G30 音频缺口沿用基线未变 |

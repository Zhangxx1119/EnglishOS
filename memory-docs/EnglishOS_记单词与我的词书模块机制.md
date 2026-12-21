---
name: EnglishOS 记单词与我的词书模块机制
description: 继续开发 EnglishOS 记单词或词书功能时使用;排查单词导入预览与卡片调度问题时使用;运行记单词模块测试和界面冒烟验证时使用
metadata:
  type: project
  category: project_architecture
  source: user
  keywords: EnglishOS, 记单词, 我的词书, WordbookService, 单词调度
---

EnglishOS（/Users/xuexin/Documents/study/project/EnglishOS）于 2026-12-19 集成「记单词 + 我的词书」模块：
- 数据：UserDatabase 迁移 v2_wordbook（currentSchemaVersion=2）新增 user_word、word_study_attempt 两表；原 target_kind=word 且 ability=listening 的 review_task 迁移为 reading。两表已加入 BackupService.userTablesInRestoreOrder，随备份、恢复、清空处理。
- 核心：Sources/EnglishOSCore/WordbookService.swift 负责自定义词条、CSV/TSV 解析预览、选项生成、作答与 recomputeWordTarget。导入推荐表头 word,phonetic,meaning,example,translation（可选 pos）；无表头 2 列按「单词,释义」，3 列以上按 word,phonetic,meaning,example,translation 顺序；行状态为 new/duplicateInFile/duplicateExisting/duplicateBuiltin/invalid，只写入 new。Engine.wordbook 暴露服务，Engine.lookup 合并自定义词。
- 学习流程：每日新词上限默认 10（偏好 wordbook_daily_new），卡片先自评 认识/模糊/不认识；认识后做「看词选义」，认读已独立（level.isPositive）后的复习改用「看义拼写」；独立记 independent 并按 3/7/14/30 天调度，模糊或不认识记 retry。目标统一为 target_kind=word、ability=reading、difficulty=basic，场景 word.recognition / word.spelling，复用 knowledge_mastery 与 review_task。内置词从词典加入复习，自定义词无预录音频时用系统合成语音朗读；离线检查会识别 uw. 前缀的自定义词任务。
- 界面：App/WordBookView.swift；AppPage/SidebarItem 增加 wordbook（侧栏「记单词」）；今天页显示待复习/新词入口；报告页增加单词统计卡片；词典可查自定义词并可「加入我的词书」；复习页单词任务跳转到记单词页作答。
- 验证：swift test 40 项通过（新增 4 项词书测试，设置 ENGLISHOS_PACK_DIR 时扩展包集成测试通过），Release xcodebuild 成功；独立 bundle id 隔离副本用 Computer Use 冒烟通过导入预览、卡片作答、自评模糊、手动添加、词典加复习、今天页与报告页入口，正式容器未写入。

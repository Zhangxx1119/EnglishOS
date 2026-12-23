# EnglishOS 2.0 · 设计交接包

2026-12-22　｜　Mac 英语学习系统　｜　以已有 5,000 词库为基线

**想体验**　用浏览器打开 [EnglishOS-2.0.html](EnglishOS-2.0.html)。先点“开始学习”，听完选择时间，试一次查看原文。进入“学习中心 → 复习与错题”体验换题。切到“系统课程”往下看知识地图。按 ⌘K 搜索 confirmed。演示记录仅保存在当前浏览器，设置中可重置。

**想开发**　从 [Qoder 执行单](QODER.md) 开始，查看[开发进度](Development-Progress.md)。原生客户端 2.0.0（3）已完成本机正式版打包、替换与升级核对，未上架或公证。以 [v1.2.3 的集成结果](../../v1.2.3/Vocabulary/Test-Report.md) 为基线。

| 阅读顺序 | 文件 | 用途 |
|---|---|---|
| 1 | [总体 PRD](EnglishOS-Overview-PRD-v2.0.md) | 产品范围、用户目标、七入口、八单元、需求 R01–R16 |
| 2 | [知识地图](Knowledge-Map.csv) | 233 个三级知识点及编号、目标、关联示范 |
| 3 | [交互规格](Interaction-Design.md) | P01–P20 页面、状态、文案、视觉与可访问性 |
| 4 | [示范课数据](Lesson-U02.json) | 九步课结构草案，未审，不能直接安装 |
| 5 | [体验与测试报告](Test-Report.md) | 原生实测、十四类测试、页面覆盖与未运行项 |
| 6 | [技术和迁移](EnglishOS-Overview-Technical-Design-v2.0.md) | 双库、协议、提交事务、回退及性能 |
| 7 | [实施清单](Backlog.csv) | 29 项任务的前置条件、工作量、证据与状态 |
| 8 | [变更记录](ChangeLog.md) · [数据库设计](Database-Design.md) · [遗留项](Pending-Issues.md) | 本轮改动、个人库增量与未完成项 |
| 9 | [走查截图](screenshots/) | 隔离档案客户端的实际运行画面 |
| 10 | [Node 回归](prototype-test.cjs) · [内存迁移预演](migration-test.py) | 开发前复跑，不触碰个人数据库 |
| 11 | [增量 DDL 草案](proposal.sql) · [只读审查](audit-readonly.sql) | 对照本地 schema。严禁直接运行 DDL 到真实档案 |
| 12 | [统一学习笔记设计](Notes-Design.md) | note 表复用、五类目标与规则、各页面入口与验证口径 |

知识表最后一列的练习编号为原型内部 0 起索引，0–8 对应示范课九步，9 静默改写，10–14 为补充练习。dict、scene、test、center、ai 分别表示词库、场景、起点自测、学习中心、教师。“-”代表仅有大纲。相关示范只覆盖模块中的部分技能。

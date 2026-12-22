# EnglishOS v1.2.3 · 5,000 词离线接入

供 Qoder 在 Mac 上实施。先读仓库根目录的 [AGENTS.md](../../../AGENTS.md) 和 [上一轮的数据库说明](../../v1.2.2/Vocabulary/Database-Design.md)。本次保留首周、旧词 ID 和原有进度，补全离线词典。完整任务见解压后的 `QODER.md`。

## 准备资源

在仓库根目录的同一个终端中执行以下命令。使用 Python 3.9+ 标准库，无需下载额外资料。

```bash
ENGLISHOS_5000_DIR="$(python3 -B Docs/v1.2.3/Vocabulary/prepare.py)" && \
  export ENGLISHOS_5000_DIR && \
  ENGLISHOS_PACK_DIR="$(mktemp -d)" && \
  export ENGLISHOS_PACK_DIR && \
  cp "$ENGLISHOS_5000_DIR"/base/B*.eospack "$ENGLISHOS_PACK_DIR/" && \
  cat "$ENGLISHOS_5000_DIR/QODER.md"
```

命令失败时先处理报错。成功后沿用这两个变量，跳过包内说明第 1 节的手动路径设置。脚本将 `EnglishOS-5000-Qoder.zip.001` 至 `.012` 依次合并到新建的临时目录，先核对原包 SHA-256，再解压、逐字节核对 [EnglishOS-5000.csv](EnglishOS-5000.csv)，运行包内校验并在临时库 `trial.sqlite` 回放。终端标准输出仅返回解压路径，校验结果写入标准错误。临时库仅供核对，勿替换应用数据库或提交临时文件。

原始 ZIP 的 SHA-256 为 `44856bd413330d37af0ba78501afd46a935b959abe7dcd5ea523e5e2710d45a9`。

## 接入与验收

1. 用临时学习档案走现有 PackManager、PackBuilder 和 GRDB 导入链路。按 B01、B02–B08、B15、VOCAB-CORE 1.2.3、VOCAB-PLUS 1.2.3 的顺序安装，接入 `data/vocabulary_catalog.json`。CORE 1.2.2 仅用于升级回归。按已装版本和稳定 ID 合并，保留更高版本和用户数据。
2. 九个课程包 208 词，核心包 292 词，增量包 4,500 词。全量按词头去重应为 5,000 词、5,002 个义项。仅装 B01 加两个词典会少 164 词。CSV 供核对，禁止把编辑材料 `review/contexts.csv` 整表导入或将待复听项标记为通过。
3. 验证离线查词、发音、分级计划、重复安装、回退与重启。按包内说明集成 Swift 测试，确认用例确实执行，运行全量测试与 macOS Release 构建。区分脚本检查、客户端实测及未测项。此次交付未安装到个人设备，未发布应用。

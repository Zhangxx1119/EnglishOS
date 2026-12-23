"""Gates G04 (基础 300 词) and G05 (常见词性) for S02."""
from .schema import make_gate
from .parts_s02_g04_a import G04_SEC_A
from .parts_s02_g04_b import G04_SEC_B
from .parts_s02_g04_check import G04_CHECK
from .parts_s02_g05_a import G05_SEC_A
from .parts_s02_g05_b import G05_SEC_B
from .parts_s02_g05_c import G05_SEC_C
from .parts_s02_g05_check import G05_CHECK

GATES = {
    "G04": make_gate(
        "G04",
        G04_SEC_A + G04_SEC_B,
        G04_CHECK,
        prerequisite_text="建议先完成 G03 自然拼读，认识 26 个字母、常见字母组合和基本音节划分，能借助首字母与字母数提示拼写短词。",
        prerequisite_gate_ids=["G03"],
        focus_note=(
            "本关使用 Starter-300.csv：15 个主题批 F01–F15（每批 20 词），首次建议每次 5 词小步滚动，在短语和短句中记词并连同词性搭配一起记。"
            "300 词中 226 个来自内置组合（B01 37 词、VOCAB-CORE 161 词、VOCAB-PLUS 28 词），74 个来自扩展包（B02–B08 等非内置组）；"
            "未安装扩展包导致缺词不是用户的错，本关拼写题优先考内置包词，不把缺包词缺失当作答错，也不把背完 300 词作为进入 G05 的前置门槛。"
        ),
    ),
    "G05": make_gate(
        "G05",
        G05_SEC_A + G05_SEC_B + G05_SEC_C,
        G05_CHECK,
        prerequisite_text="建议先完成 G04，熟悉人称、动作、时间、场所、描述与沟通类基础 300 词中的常见短句。",
        prerequisite_gate_ids=["G04"],
        focus_note=(
            "核心方法：先看词在句子里干什么活，再按位置与形态线索判断词性。同一拼写可兼多种词性（如 work、update、check 可作名词或动词），"
            "posTagging 题一律给出完整句子并用【】标出目标词以消除歧义；句中【update】在 I update the file 中是动词，在 Thanks for the update 中是名词。"
        ),
    ),
}

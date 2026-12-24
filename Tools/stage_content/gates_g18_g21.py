"""EnglishOS v2.1 Stage Learning: G18–G21 content assembly."""
from .schema import make_gate
from .parts_g18_21_18 import G18_SECTIONS, G18_CHECK
from .parts_g18_21_19a import G19_SECTIONS_A
from .parts_g18_21_19b import G19_SECTIONS_B, G19_CHECK
from .parts_g18_21_20a import G20_REQUIRED_SECTION, G20_CHECK
from .parts_g18_21_20b import G20_EXTENSIONS
from .parts_g18_21_21a import G21_SECTIONS_A
from .parts_g18_21_21b import G21_SECTIONS_B, G21_CHECK

GATES = {
    "G18": make_gate(
        "G18",
        G18_SECTIONS,
        G18_CHECK,
        prerequisite_text='已掌握动词原形、be 动词变化以及一般过去时的基本表达（建议先完成第 14–17 关）。',
        prerequisite_gate_ids=["G14", "G16", "G17"],
        focus_note="先分清三种未来视角：will 表临时决定/预测/承诺，be going to 表事先打算/有迹象，现在进行时表已约好的日程。",
    ),
    "G19": make_gate(
        "G19",
        G19_SECTIONS_A + G19_SECTIONS_B,
        G19_CHECK,
        prerequisite_text='已掌握动词过去式与过去分词的基本区别以及一般过去时（建议先完成 第 14、17 关）。',
        prerequisite_gate_ids=["G14", "G17"],
        focus_note="核心抓两条：have/has + 过去分词连到现在；already 站句中肯定句，yet 站句尾否疑句；since 接起点、for 接时长且短暂动词要换延续表达。",
    ),
    "G20": make_gate(
        "G20",
        [G20_REQUIRED_SECTION] + G20_EXTENSIONS,
        G20_CHECK,
        prerequisite_text='已掌握一般过去时和过去分词概念（建议先完成 第 14、17、19 关）。',
        prerequisite_gate_ids=["G14", "G17", "G19"],
        focus_note="本关只有第 1 节「过去进行时」为必修；其余 3 个小节为可展开拓展，拓展选学，不计必修分母、不影响进入下一关。",
    ),
    "G21": make_gate(
        "G21",
        G21_SECTIONS_A + G21_SECTIONS_B,
        G21_CHECK,
        prerequisite_text='已掌握动词原形以及基本否定、疑问句语序（建议先完成 第 9、10、14 关）。',
        prerequisite_gate_ids=["G09", "G10", "G14"],
        focus_note="统一口诀：情态动词后一律接动词原形（无人称三单 -s、不加 to、否定直接加 not、疑问直接提前）。",
    ),
}

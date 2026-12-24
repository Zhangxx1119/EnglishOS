# -*- coding: utf-8 -*-
'Stage Learning gates 第 22–25 关 (S06: 被动、非谓语、从句复合句、进阶语法与长句).'

from .schema import make_gate
from .parts_g22_25_1 import G22_SEC_1, G22_SEC_2, G22_SEC_3, G22_SEC_4, G22_CHECK
from .parts_g22_25_2 import G23_SEC_1, G23_SEC_2, G23_SEC_3, G23_SEC_4, G23_CHECK
from .parts_g22_25_3 import G24_SEC_1, G24_SEC_2, G24_SEC_3
from .parts_g22_25_4 import G24_SEC_4, G24_SEC_5, G24_SEC_6, G24_CHECK
from .parts_g22_25_5 import G25_SEC_1, G25_SEC_2, G25_SEC_3
from .parts_g22_25_6 import G25_SEC_4, G25_SEC_5, G25_SEC_6, G25_CHECK


GATES = {
    "G22": make_gate(
        "G22",
        [G22_SEC_1, G22_SEC_2, G22_SEC_3, G22_SEC_4],
        G22_CHECK,
        prerequisite_text='建议先完成一般现在时（第 15 关）、一般过去时（第 17 关）与情态动词（第 21 关），并能辨认简单句的主语、谓语和宾语。',
        prerequisite_gate_ids=["G21"],
        focus_note="被动核心公式是 be + 过去分词：时态变化只改 be，原句宾语提前作主语后 be 跟着新主语的人称数走；情态被动用 情态动词 + be done。",
    ),
    "G23": make_gate(
        "G23",
        [G23_SEC_1, G23_SEC_2, G23_SEC_3, G23_SEC_4],
        G23_CHECK,
        prerequisite_text='已完成被动语态（第 22 关），能识别句中的限定谓语动词与过去分词形式。',
        prerequisite_gate_ids=["G22"],
        focus_note="先确立“一句一个谓语核心”的原则，再按句中位置与主动/被动关系给第二个动词选帽子：to do、doing 或 done，特别留意介词（含 look forward to 中的 to）后只接 doing。",
    ),
    "G24": make_gate(
        "G24",
        [G24_SEC_1, G24_SEC_2, G24_SEC_3, G24_SEC_4, G24_SEC_5, G24_SEC_6],
        G24_CHECK,
        prerequisite_text='已学完非谓语动词（第 23 关），掌握五种基本句型，能避免在单句中堆砌两个无谓连接的谓语。',
        prerequisite_gate_ids=["G23"],
        focus_note="先看连词两侧是不是完整句，分清并列句与从句；所有名词性从句与从句修饰结构都守陈述语序，牢记 although 不配 but、because 不配 so。",
    ),
    "G25": make_gate(
        "G25",
        [G25_SEC_1, G25_SEC_2, G25_SEC_3, G25_SEC_4, G25_SEC_5, G25_SEC_6],
        G25_CHECK,
        prerequisite_text='已完成从句与复合句（第 24 关），熟悉 that/which/because/when 等引导词，掌握基本时态与非谓语。',
        prerequisite_gate_ids=["G24"],
        focus_note="抓句型信号词与时态配对（条件与虚拟退一步、(should) do 用原形、强调句去掉法），阅读长句用括号法隔离从句和介词短语锁定主句主干。",
    ),
}

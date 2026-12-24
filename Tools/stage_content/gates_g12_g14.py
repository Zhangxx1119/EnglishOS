'EnglishOS Stage Learning 第 12 关, 第 13 关, 第 14 关富教学与题库组装。'
from .schema import make_gate
from .parts_g12_14_1 import G12_SEC_1_3
from .parts_g12_14_2 import G12_SEC_4_7
from .parts_g12_14_3 import G12_CHECK
from .parts_g12_14_4 import G13_SECTIONS
from .parts_g12_14_5 import G13_CHECK
from .parts_g12_14_6 import G14_SEC_1_3
from .parts_g12_14_7 import G14_SEC_4_5
from .parts_g12_14_8 import G14_SEC_6_7
from .parts_g12_14_9 import G14_CHECK

G12 = make_gate(
    "G12",
    G12_SEC_1_3 + G12_SEC_4_7,
    G12_CHECK,
    prerequisite_text='建议先完成第 11 关（名词、代词与冠词），认识常见名词、代词和冠词的基本用法，再进入形容词、副词和介词学习。',
    prerequisite_gate_ids=["G11"],
    focus_note="聚焦比较级/最高级规则与不规则拼写、比较对象对等，频率与方式副词位置及拼写，时间/位置介词 in/on/at 等搭配，以及日期写法与 UTC+8 时区表达。",
)

G13 = make_gate(
    "G13",
    G13_SECTIONS,
    G13_CHECK,
    prerequisite_text='已完成第 12 关的比较级、副词和介词学习，认识常见名词复数。',
    prerequisite_gate_ids=["G12"],
    focus_note="聚焦第三人称单数拼写与 does/doesn't/Did 后还原、复数与不可数主语（含 of 短语干扰），以及 there be、either...or、together with、each/every 等就近与就远原则。",
)

G14 = make_gate(
    "G14",
    G14_SEC_1_3 + G14_SEC_4_5 + G14_SEC_6_7,
    G14_CHECK,
    prerequisite_text='已完成第 13 关主谓一致，能识别主语单复数和一般现在时三单用法。',
    prerequisite_gate_ids=["G13"],
    focus_note="聚焦动词五种形式（work/go/write/send/be 对照表）、-s 与 -ed 拼写与词尾读音、过去式与过去分词分工、-ing 变化及 AAA/ABB/ABC 不规则变化。",
)

GATES = {"G12": G12, "G13": G13, "G14": G14}

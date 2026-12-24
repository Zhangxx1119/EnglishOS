'EnglishOS v2.1 阶段学习：第 15、16、17 关 富教学与题库汇总模块。'
from .schema import make_gate, make_section
from .parts_g15_17_g15 import G15_SECTIONS, G15_CHECK
from .parts_g15_17_g16 import G16_SECTIONS, G16_CHECK
from .parts_g17 import G17_SECTION_SPECS, G17_CHECK

_G17_SECTIONS = []
for _spec in G17_SECTION_SPECS:
    _kw = dict(_spec)
    _topic = _kw.pop("topic")
    _slug = _kw.pop("slug")
    _title = _kw.pop("title")
    _G17_SECTIONS.append(make_section("G17", _topic, _slug, _title, **_kw))

G15 = make_gate(
    "G15", G15_SECTIONS, G15_CHECK,
    prerequisite_text='前置建议先完成第 8 关（be 动词 am/is/are 与人称搭配）、第 13 关（主谓一致与第三人称单数识别）、第 14 关（动词原形与三单形式变化）。本关的否定和疑问不需要在动词前加 am/is/are，先分清 be 动词句与实义动词句会学得更快。',
    prerequisite_gate_ids=["G08", "G13", "G14"],
    focus_note="重点跑通一般现在时的三大场景（习惯、客观事实、频率）与三单拼写，并把 don't/doesn't、Do/Does 后动词还原成原形。",
)

G16 = make_gate(
    "G16", G16_SECTIONS, G16_CHECK,
    prerequisite_text='前置建议掌握第 8 关（be 动词 am/is/are 的选择与缩写）和第 15 关（一般现在时表习惯与状态动词的基本概念），这样对比 every day 与 right now 时不会把两套结构混在一起。',
    prerequisite_gate_ids=["G08", "G15"],
    focus_note="抓住 am/is/are + doing 两件套结构、-ing 四类拼写、now/right now/Look! 信号词和常见状态动词不进进行时的例外。",
)

G17 = make_gate(
    "G17", _G17_SECTIONS, G17_CHECK,
    prerequisite_text='前置知识为第 9 关（实义动词与助动词 do/does/did 的分工、be 的辅助作用）、第 10 关（肯定、否定与一般疑问句的基本句式）和第 14 关（动词五种形式，尤其是原形、过去式与不规则变化的对照）。本关答错后可快速回看对应小节，不需要退回重学整关。',
    prerequisite_gate_ids=["G09", "G10", "G14"],
    focus_note="本关按 7 个小节循序渐进推进：先看过去时间信号，再练规则与不规则过去式，随后掌握 didn't 和 Did 后动词还原，分清 was/were 与 did 两条分支，最后在新语境独立写出否定句与疑问句。",
)

GATES = {"G15": G15, "G16": G16, "G17": G17}

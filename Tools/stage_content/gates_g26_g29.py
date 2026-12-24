'Stage Learning gates 第 26–29 关 assembly (第 26 关高频短语, 第 27 关常用句型, 第 28 关翻译与自主造句, 第 29 关阅读专项).'
from .schema import make_gate
from .parts_g26_29_g26a import G26_A
from .parts_g26_29_g26b import G26_B
from .parts_g26_29_g26c import G26_CHECK
from .parts_g26_29_g27a import G27_A
from .parts_g26_29_g27b import G27_B
from .parts_g26_29_g27c import G27_CHECK
from .parts_g26_29_g28a import G28_A
from .parts_g26_29_g28b import G28_B
from .parts_g26_29_g28c import G28_C
from .parts_g26_29_g28d import G28_CHECK
from .parts_g26_29_g29a import G29_A
from .parts_g26_29_g29b import G29_B
from .parts_g26_29_g29c import G29_CHECK


GATES = {
    "G26": make_gate(
        "G26",
        G26_A + G26_B,
        G26_CHECK,
        prerequisite_text='建议已完成第 25 关并具备基本动词时态、名词单复数与代词宾格概念，能把简单词组连成短句。',
        prerequisite_gate_ids=["G25"],
        focus_note="本关把动词短语、介词搭配、固定搭配与常见语块放进工作与生活的真实短句里练，不依赖音频或长篇阅读材料。",
    ),
    "G27": make_gate(
        "G27",
        G27_A + G27_B,
        G27_CHECK,
        prerequisite_text='建议已学过第 26 关高频短语，并掌握第 21 关情态动词（could/would/should）后接动词原形的基本用法。',
        prerequisite_gate_ids=["G26"],
        focus_note="围绕请求、确认、建议、说明原因和礼貌催办五种沟通目的选句型，重点练得体语气与准确句架。",
    ),
    "G28": make_gate(
        "G28",
        G28_A + G28_B + G28_C,
        G28_CHECK,
        prerequisite_text='建议已完成第 27 关常用句型，并学过第 15–18 关基础时态、第 22 关被动语态与第 24 关从句复合句的基本概念。',
        prerequisite_gate_ids=["G27"],
        focus_note="严格按词→短语→短句→时态→句型→复句→段落→自由表达八个小目标逐格推进，每步先给支架再撤支架，全程书面表达。",
    ),
    "G29": make_gate(
        "G29",
        G29_A + G29_B,
        G29_CHECK,
        prerequisite_text='建议已完成第 28 关翻译与自主造句，具备基础词汇量和常见句型识别能力。',
        prerequisite_gate_ids=["G28"],
        focus_note="先短后长、先有支架再独立完成：从短句和对话过渡到分级短文、邮件、需求与技术文档，练习回原文定位。",
    ),
}

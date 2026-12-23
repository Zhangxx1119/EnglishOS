"""Stage Learning gates G09 (实义动词与助动词), G10 (肯定、否定与疑问), G11 (名词、代词与冠词)."""
from .schema import make_gate
from .parts_g09_11_09 import G09_SECTIONS
from .parts_g09_11_10a import G10_SECTIONS_A
from .parts_g09_11_10b import G10_SECTIONS_B
from .parts_g09_11_11a import G11_SECTIONS_A
from .parts_g09_11_11b import G11_SECTIONS_B
from .parts_g09_11_checks1 import G09_CHECK, G10_CHECK
from .parts_g09_11_checks2 import G11_CHECK

G09 = make_gate(
    "G09",
    G09_SECTIONS,
    G09_CHECK,
    prerequisite_text="建议先完成 G08（be 动词），能熟练用 am/is/are 表达状态。",
    prerequisite_gate_ids=["G08"],
    focus_note=(
        "本关聚焦实义动词与助动词的角色分工：及物接宾语与不及物接介词（send the file vs arrive at the office / happen）；"
        "do/does/did 帮疑问、否定、强调且后接动词原形；have 表“拥有/吃”与作完成时帮手（has finished）的初步区分；"
        "be 看后面跟什么判断系动词或助动词（is a teacher / is working / is made）。"
        "现在进行时、现在完成时和被动语态的完整规则留给 G16、G19、G22，本关只建立初步辨认能力。"
    ),
)

G10 = make_gate(
    "G10",
    G10_SECTIONS_A + G10_SECTIONS_B,
    G10_CHECK,
    prerequisite_text="建议先完成 G09（实义动词与助动词），理解 do/does/did 与 be 的助动角色。",
    prerequisite_gate_ids=["G09"],
    focus_note=(
        "本关按“有 be 用 be，有情态动词用情态动词，普通实义动词请 do/does/did（后接原形）”打通陈述、否定、一般疑问和特殊疑问的转换；"
        "掌握 what/who/where/when/why/how/which/whose/how many/how long 及“疑问词 + 一般疑问句语序”（疑问词作主语时不加 do，如 Who called you?）；"
        "掌握祈使句（动词原形、Don't、Let's）、感叹句（What + (a/an) + 名词短语 vs How + 形/副）和 there be（就近原则，绝不写 There have）。"
        "can 等情态动词先作为常见搭配整块使用，系统规则见 G21。"
    ),
)

G11 = make_gate(
    "G11",
    G11_SECTIONS_A + G11_SECTIONS_B,
    G11_CHECK,
    prerequisite_text="建议先完成 G10（肯定、否定与疑问），掌握基本陈述与问句语序。",
    prerequisite_gate_ids=["G10"],
    focus_note=(
        "本关建立名词、代词、冠词和数量词的基础框架：名词规则与不规则复数及 data 不可数坑；water/advice/information/work/furniture 不可数搭配；"
        "'s 与 of 所有格及 teachers'；人称代词主宾格；形物代后接名词、名物代不接名词与反身代词；a/an 看读音（an hour / a university）、the 特指与零冠词；"
        "11 个常用数量词搭配。三单主谓一致的系统规则在 G13 进一步展开。"
    ),
)

GATES = {
    "G09": G09,
    "G10": G10,
    "G11": G11,
}

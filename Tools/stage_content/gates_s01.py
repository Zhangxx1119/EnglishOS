"""Stage S01 sample gates G01-G03 (editorial-preview content)."""
from .schema import make_gate

from .parts_s01_g01_1 import G01_SEC_1
from .parts_s01_g01_2 import G01_SEC_2
from .parts_s01_g01_3 import G01_SEC_3
from .parts_s01_g01_check import G01_CHECK

from .parts_s01_g02_1 import G02_SEC_1
from .parts_s01_g02_2 import G02_SEC_2
from .parts_s01_g02_3 import G02_SEC_3
from .parts_s01_g02_4 import G02_SEC_4
from .parts_s01_g02_check import G02_CHECK

from .parts_s01_g03_1 import G03_SEC_1
from .parts_s01_g03_2 import G03_SEC_2
from .parts_s01_g03_3 import G03_SEC_3
from .parts_s01_g03_4 import G03_SEC_4
from .parts_s01_g03_5 import G03_SEC_5
from .parts_s01_g03_check import G03_CHECK

GATES = {
    "G01": make_gate(
        "G01",
        G01_SEC_1 + G01_SEC_2 + G01_SEC_3,
        G01_CHECK,
        prerequisite_text="零基础可直接从本关开始；只要能看懂中文说明即可，不要求预先会读英语单词。",
        prerequisite_gate_ids=[],
        focus_note='教学预览草稿（非官方审校结论）。全程纯文本与音标符号练习，不依赖音频、麦克风或网络；页面上的示范朗读按钮仅作自愿辅助，不影响作答与判分。',
    ),
    "G02": make_gate(
        "G02",
        G02_SEC_1 + G02_SEC_2 + G02_SEC_3 + G02_SEC_4,
        G02_CHECK,
        prerequisite_text='建议先完成第 1 关（分清字母大小写、字母名称与字母在单词里的常见音），再进入音标学习。',
        prerequisite_gate_ids=["G01"],
        focus_note="教学预览草稿（非官方审校结论）。全关统一采用美式无冒号 IPA 记音：长 E 音写作 /i/（不写长音后缀），并说明与 KK 常见写法的对应。所有练习均为纯文本符号与口型要领判断，可在无音频、无麦克风、无网络环境下完成。",
    ),
    "G03": make_gate(
        "G03",
        G03_SEC_1 + G03_SEC_2 + G03_SEC_3 + G03_SEC_4 + G03_SEC_5,
        G03_CHECK,
        prerequisite_text='建议先完成第 1 关与第 2 关（熟悉字母名称和常用美式音标符号），再学习自然拼读规则。',
        prerequisite_gate_ids=["G01", "G02"],
        focus_note='教学预览草稿（非官方审校结论）。音标沿用第 2 关统一的无冒号美式写法。所有拼读规则推理、音节计数、切分与拼写题都只考文本与符号，不依赖音频或麦克风；页面手动示范音仅作自愿辅助。',
    ),
}

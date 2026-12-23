"""G03 section 3: 尾 e (magic-e)."""
from .schema import make_section, q_choice, q_multi, q_tf, q_text

G03_SEC_3 = [
    make_section(
        "G03", "尾 e", "magic-e", "尾 e（魔法 e）：一个哑巴字母 e 改变元音的命运",
        order=3,
        objective="学完掌握“元音字母 + 单辅音字母 + 不发音尾 e”（V-C-e）结构下魔法 e 让前面元音读字母名称音的规律，能做发音与拼写的双向转换（name、kite、home、cute、note、cap/cape 等），并知道 have、give、come 等常见例外。",
        explanation=(
            "上一节我们学了闭音节“关门读短音”。这一节认识一位神通广大的小魔法师——词尾不发音的字母 e，英语里管它叫 magic e（魔法 e）、silent e（静音 e）或简单叫“尾 e”。先看本关 Roadmap 里的经典一对：kit 和 kite。kit /kɪt/ 是“工具箱、成套工具”（小盒子装工具），是闭音节 CVC 结构，元音 i 被 t 关门读短音 /ɪ/；如果在 kit 末尾添一个不发音的 e，写成 kite /kaɪt/，它立刻变身成“风筝”！读音上前面的 i 从短音 /ɪ/ 变成了字母 I 的名称音 /aɪ/，而后面的 e 自己一声不吭。"
            "【魔法 e 的工作原理】典型结构写成代号是 V-C-e（V 是一个元音字母 a/e/i/o/u，C 是一个辅音字母，e 是站在单词最末尾的哑巴 e）。注意：元音字母和尾 e 之间**只隔着一个辅音字母**。末尾的 e 自己不发音，但它把力量“隔空传”给前面隔着一个辅音的元音字母，让这个元音读自己的**字母名称音**（复习 G01/G02：字母 A 的名称音是 /eɪ/，字母 I 是 /aɪ/，字母 O 是 /oʊ/，字母 U 是 /ju/，字母 E 是 /i/）。这就是为什么名字 name、风筝 kite、家 home、可爱的 cute、笔记 note 里的元音都读得“长长的、像报名字”。"
            "【四组主力发音与拼写双向转换】请把下面每一对“短音词 → 加 e 长音词”当成本节的骨架背下来，音标全部按 G02 统一无冒号体系书写："
            "1）a_e → /eɪ/（A 的名称音）：cap /kæp/（帽子）→ cape /keɪp/（披风）（这也是本关 Roadmap 的招牌例词 cap → cape：帽子变披风，只差一个尾 e）；name /neɪm/（名字）、cake /keɪk/（蛋糕）、lake /leɪk/（湖）、late /leɪt/（迟的/晚的）；还有 mad /mæd/（生气的）→ made /meɪd/（制作，make 的过去式）、mat /mæt/（小垫子）→ mate /meɪt/（伙伴）、tap /tæp/（水龙头；轻敲）→ tape /teɪp/（胶带；磁带）。规律：没有 e 时 a 读梅花音 /æ/，加了尾 e 后 a 变 /eɪ/。"
            "2）i_e → /aɪ/（I 的名称音）：kit /kɪt/（工具箱）→ kite /kaɪt/（风筝）；bit /bɪt/（一点点、小块）→ bite /baɪt/（咬，i 读 /aɪ/ 不是 /i/！）；Tim /tɪm/（人名蒂姆）→ time /taɪm/（时间）；nine /naɪn/（九）、five /faɪv/（五，注意 five 符合 i 读 /aɪ/）、like /laɪk/（喜欢）。再次提醒一个易错点：字母 **I** 的名称音是双元音 /aɪ/（像“爱”滑一下），**不是 /i/**！/i/ 是字母 E 的名称音。所以 bite、time、kite 里的元音一律标 /aɪ/。"
            "3）o_e → /oʊ/（O 的名称音）：hop /hɑp/（单脚跳）→ hope /hoʊp/（希望）；not /nɑt/（不）→ note /noʊt/（笔记、便条、音符）；home /hoʊm/（家）、nose /noʊz/（鼻子）、rose /roʊz/（玫瑰花）、stone /stoʊn/（石头）。没有尾 e 时美式短 o 读大嘴 /ɑ/（如 hop、not），加上尾 e 后 o 变成双元音 /oʊ/（如 hope、note）。"
            "4）u_e → /ju/（U 的名称音）：cub /kʌb/（幼兽、幼崽）→ cube /kjub/（立方体、小方块）；cute /kjut/（可爱的，如 a cute cat 一只可爱的猫）；mute /mjut/（静音的，手机“静音”按钮常写 mute，m-u-t-e 标准 V-C-e！）。cute 音标写 /kjut/（k 后面紧跟 /j/ 再滑向 /u/，合起来就是我们听感上的“kyu”），cube 写 /kjub/，mute 写 /mjut/，全都符合本关无冒号写法（不把 /u/ 写成带后缀的形式）。字母 E 的尾 e 组合 e_e 很少见，入门阶段把 a_e、i_e、o_e、u_e 四组练熟就够用。"
            "【发音 → 拼写怎么推】反过来，如果题目给你一个音标（或你在心里知道一个词怎么读），让你写出拼写，可以走三步：第 1 步看音标元音是不是名称音（/eɪ/ → 用字母 a；/aɪ/ → 用字母 i；/oʊ/ → 用字母 o；/ju/ → 用字母 u）。第 2 步看元音音标后面是不是只跟了一个辅音音（如 /m/、/t/、/k/、/p/）收尾，并且没有别的元音搭档。第 3 步把这个辅音字母写在元音后面，最后在词尾补一个不发音的 e。例如：/neɪm/ → 元音 /eɪ/ 选 a，辅音 /m/ 写 m，补 e → name；/kaɪt/ → i + t + e → kite；/noʊt/ → o + t + e → note；/kjut/ → u + t + e → cute。注意如果音标里的 /eɪ/ 是用字母组合 ai 或 ay 拼的（如 train 用 ai、day 用 ay），拼写方式就不一样，要结合位置规律选，不能所有 /eɪ/ 都乱加尾 e。"
            "【加后缀的小魔法变化】尾 e 还影响单词变形：以不发音 e 结尾的动词加上 -ing（表示“正在……”）时，英语惯例是**先去掉末尾的 e，再加上 ing**，例如 make → making、take → taking、write → writing、hike → hiking。写成 makeing 是初学者最常犯的拼写错误。有人担心：去掉了 e，make 里的 a 岂不是要变回短音？其实没有，因为加上 ing 后 mak- 后面紧跟的是元音字母 i，音节切分变成 ma·king（开音节），a 照样读 /eɪ/，所以 making 音标是 /ˈmeɪkɪŋ/，读音很顺。"
            "【最重要的一句话：尾 e 常有例外！】本关 Roadmap 规则原话就是“比较 kit 和 kite。末尾不发音的 e 常改变前面元音的读法，也有例外”。最常考也最高频的例外有三个，必须当“刺头单词”单独记牢：**have /hæv/**（有，a 读短音 /æ/，不读 /eɪ/！不是“哈呜”也不是 /heɪv/）；**give /gɪv/**（给，i 读短音 /ɪ/，不读 /aɪ/！对比同样 -ive 拼写的 dive 潜水读 /daɪv/：dive 按规律读 /aɪ/，give 偏要读短音 /ɪ/）；**come /kʌm/**（来，o 读短音 /ʌ/，不读 /oʊ/，与 home /hoʊm/ 对比）。另外像 house /haʊs/（房子）末尾虽然也有 e，但元音部分是 ou 两个字母组成的组合（整体读 /aʊ/），并不是“单个元音字母 + 一个辅音 + e”的标准 V-C-e 结构，所以 ou 按自己的组合规律读 /aʊ/，不能硬套 a 变 /eɪ/ 或 o 变 /oʊ/。遇到生词，先用规则大胆预测，再对照词典音标里的元音符号（短音还是名称音）验证——这就是拼读小达人的工作方法。手动示范音可在页面点击播放，不是做题前提。"
        ),
        why="英语中有成千上万的常用词以尾 e 结尾（name、time、home、like、make、note、hope），不懂魔法 e 就会把 time 读成“提姆”、把 home 读成“霍姆”；而掌握“规律 + have/give/come 例外”，日常词汇拼读和默写准确率会飞跃。",
        scenarios=[
            "阅读绘本时看到 kit 和 kite、cap 和 cape 等只差一个 e 的词，知道为什么意思和读音都变了",
            "根据词典音标（如 /neɪm/、/kaɪt/）反推单词拼写时记得在词尾补上魔法 e",
            "在手机菜单看到 mute（静音）、在便签写 name 或 note 时立刻正确读对",
        ],
        rules=[
            "典型魔法 e 结构是 V-C-e（元音字母 + 一个辅音字母 + 末尾不发音 e）：末尾 e 本身不发音，让前面元音读字母名称音（/eɪ, aɪ, oʊ, ju/）。",
            "四组主力转换要背熟：a_e → /eɪ/（name、cape、made），i_e → /aɪ/（kite、bite、time），o_e → /oʊ/（home、note、hope），u_e → /ju/（cute、cube、mute）。",
            "短音词加尾 e 的对照：cap→cape、kit→kite、hop→hope、bit→bite、not→note、cub→cube；去掉尾 e 回到闭音节短音。",
            "发音推拼写：/eɪ/ 对 a、/aɪ/ 对 i（不是 e！）、/oʊ/ 对 o、/ju/ 对 u，末尾只有一个辅音收尾时补写尾 e（如 /kaɪt/ → k-i-t-e）；若 /eɪ/ 属 ai/ay 组合词（train、day）则按组合位置拼。",
            "尾 e 著名例外必背：have /hæv/（a 读 /æ/）、give /gɪv/（i 读 /ɪ/，对比 dive /daɪv/）、come /kʌm/（o 读 /ʌ/）；以不发音 e 结尾的动词加 -ing 先去 e（make → making）。",
        ],
        examples=[
            ("cap → cape（/kæp/ → /keɪp/）", "帽子 → 披风：加尾 e 后 a 从短音 /æ/ 变成名称音 /eɪ/。", "末尾 e 自己不发音，只负责给前面的 a 变身。"),
            ("kit /kɪt/ → kite /kaɪt/", "工具箱 → 风筝：i 从短音 /ɪ/ 变成字母 I 的名称音 /aɪ/。", "注意 i 的名称音是 /aɪ/，不是字母 E 的名称音 /i/。"),
            ("bit /bɪt/ → bite /baɪt/，hop /hɑp/ → hope /hoʊp/", "bit 是“一点点”、bite 是“咬”；hop 是“跳”、hope 是“希望”。", "四组短音变长音的规律完全平行：/ɪ/→/aɪ/，/ɑ/→/oʊ/。"),
            ("name /neɪm/、home /hoʊm/、note /noʊt/、cute /kjut/", "name 是名字，home 是家，note 是笔记/便条，cute 是可爱的。", "这四个词都是 V-C-e，末尾 e 均不发音，元音读名称音。"),
            ("dive /daɪv/ 对比 give /gɪv/", "dive 是潜水（i 读 /aɪ/ 符合规则），give 是给（i 读短音 /ɪ/ 是例外）。", "只换一个首字母，元音一个守规则一个破规则，必须成对记住。"),
            ("make → making /ˈmeɪkɪŋ/", "make 是制作，making 是“正在制作”（make 的 -ing 形式）。", "去尾 e 再加 ing；后面紧跟元音字母 i，a 仍读名称音 /eɪ/。"),
        ],
        contrasts=[
            ("把 bite /baɪt/ 错标成 /bit/", "bite（咬）标作 /baɪt/，bit（一点点）标作 /bɪt/", "字母 I 的名称音是双元音 /aɪ/；/i/ 是字母 E 的名称音，bite 里的元音是 i 的名称音。"),
            ("认为所有以 e 结尾的词都读名称音，把 give 读成 /gaɪv/", "give 读 /gɪv/（给），have 读 /hæv/（有），come 读 /kʌm/（来）", "尾 e 规律是“常这样”而非“必定这样”，give、have、come 是必须牢记的高频例外。"),
            ("加 -ing 时保留末尾 e，写成 makeing", "写作 making（去掉 e 再加 ing）", "英语拼写惯例：不发音尾 e 后接以元音开头的后缀（如 -ing）时要去掉 e。"),
        ],
        mistakes=[
            ("给末尾的魔法 e 本身配音，把 name 读成“内姆-诶”", "以为写在末尾的字母 e 也一定要发出声音。", "读尾 e 词时用手指盖住最后一个 e，只读剩下部分的辅音收尾（name 读到 m 就停）。"),
            ("把 i 的名称音 /aɪ/ 和 e 的名称音 /i/ 张冠李戴", "看到 kite、time 里的 i 就标成 /i/（写成 /kɪt/ 或 /tim/）。", "默背字母名称音对应表：Aa=/eɪ/，Ee=/i/，Ii=/aɪ/，Oo=/oʊ/，Uu=/ju/，哪个字母配哪个音标要严丝合缝。"),
            ("听到双元音就直接按汉语拼音或直觉拼字母", "把 /taɪm/ 写成 taim 或 tiam，漏掉标准 i-e 结构。", "记住 /aɪ/ 在词尾辅音前常由 i + 辅音 + e 拼写（time、bite、kite、like、nine），不要随手写 ai 再加尾 e。"),
        ],
        summary="尾 e 魔法一句话：VCe 末尾 e 哑巴，前面单辅隔元音读名称音——a→/eɪ/（name、cape），i→/aɪ/（kite、bite、time），o→/oʊ/（home、note、hope），u→/ju/（cute、cube）；例外死背 have /hæv/、give /gɪv/、come /kʌm/。",
        review_tip="把 cap/cape、kit/kite、hop/hope、bit/bite、not/note 五组词做正反卡片，正面写短音词背面写加 e 词及两个音标；再单独贴一张“例外红卡”写 have、give、come 的音标。",
        prerequisite="建议先学完 G03 第 2 节闭音节（理解关门短音）并熟悉 G01 字母名称音与 G02 音标符号。",
        avoid_default="先用手指盖住词尾 e，看元音和尾 e 之间是不是只夹一个辅音字母，再判断元音该读短音还是名称音。",
        practice=[
            q_choice(
                "比较 kit 和 kite 这两个词：kit 音标是 /kɪt/（工具箱），kite 音标是 /kaɪt/（风筝）。下面哪种解释准确说明了末尾字母 e 的作用？",
                [
                    "kite 末尾的 e 要大声读成 /ɛ/，所以 kite 实际读成“k-i-t-诶”四个音",
                    "kit 是闭音节，i 被 t 关门读短音 /ɪ/；kite 末尾多了一个不发音的 e，让隔着一个辅音 t 的元音 i 改读名称音 /aɪ/",
                    "kite 里的 i 仍然读短音 /ɪ/，只是因为词变长了所以多读一会儿",
                    "kit 和 kite 读音完全一样，区别只在意思",
                ], 1,
                "kit 是 CVC 闭音节，i 读短音 /ɪ/。kite 的拼写是 k-i-t-e，末尾 e 是哑巴字母不发音，它让前面隔着一个辅音 t 的 i 改读字母名称音 /aɪ/，所以整词读 /kaɪt/（风筝）。A 给哑巴 e 加了声音；C 没抓住元音音变；D 混淆了两个完全不同的词。",
                key_point="kit 与 kite 尾 e 机制理解", hint="看两个词的音标：一个是 /kɪt/（带 ɪ），一个是 /kaɪt/（带 aɪ）。",
                avoid="写 kit 和 kite 时把最后的 e 圈成虚线，标注“我不发声，只让 i 变 /aɪ/”。", family="g03-magic-concept",
            ),
            q_choice(
                "cap 是“帽子”（读 /kæp/），在末尾加上一个字母 e 变成 cape。下面关于 cape 的音标和词义说法正确的是哪一项？",
                [
                    "cape 读 /kæp/，意思还是帽子，和 cap 一模一样",
                    "cape 读 /keɪp/，意思是帽子（cap 才是披风）",
                    "cape 读 /kʌp/，意思是杯子",
                    "cape 读 /keɪp/，意思是“披风”；末尾 e 不发音，它使前面的 a 从短音 /æ/ 改读名称音 /eɪ/",
                ], 3,
                "cap /kæp/（帽子）是闭音节短音词；加上尾 e 构成 V-C-e 结构后，a 读名称音 /eɪ/，词义变成 cape /keɪp/（披风）。A 无视了拼写和读音变化；B 把帽子和披风的意思弄反了；C 错把元音换成了 u 的短音 /ʌ/（杯子是 cup /kʌp/）。",
                key_point="cap → cape 词义与音标变化", hint="cap 短 a 是 /æ/，cape 里 a 读 A 的名称音 /eɪ/。",
                avoid="画一顶帽子写 cap /kæp/，画一件超人披风写 cape /keɪp/，用图像锁死词义。", family="g03-magic-pair",
            ),
            q_choice(
                "根据音标和中文词义选正确拼写：音标是 /noʊt/（元音是双元音 /oʊ/，末尾是辅音 /t/，词尾没有另外的元音声音），意思是“笔记、便条”。",
                ["not（不）", "net（网）", "note", "nut（坚果）"], 2,
                "/noʊt/ 对应 note（笔记、便条）：n 对应 /n/，o 在尾 e 结构里读名称音 /oʊ/，t 对应 /t/，末尾 e 不发音，所以拼写是 n-o-t-e。其余三个都是真单词但读音不同：not /nɑt/（不）、net /nɛt/（网）、nut /nʌt/（坚果），它们的元音全是闭音节短音，都没有尾 e。",
                key_point="由 /noʊt/ 反推 note 拼写", hint="元音读 /oʊ/ 说明用字母 o，而且词尾大概率有魔法 e。",
                avoid="按音标写完 not 后检查一下元音是不是 /oʊ/：短音 not 是 /nɑt/，差一个尾 e 味道全变。", family="g03-magic-sound-to-spell",
            ),
            q_multi(
                "下面哪些单词符合典型“魔法 e 规则”——即末尾不发音的 e 让前面的元音字母读了字母名称音？（多选）",
                [
                    "name（名字，音标 /neɪm/）",
                    "have（有，音标 /hæv/）",
                    "home（家，音标 /hoʊm/）",
                    "cute（可爱的，音标 /kjut/）",
                ], [0, 2, 3],
                "A 的 name 中 a 读名称音 /eɪ/；C 的 home 中 o 读名称音 /oʊ/；D 的 cute 中 u 读名称音 /ju/（音标 /kjut/ 里的 /ju/ 就是字母 U 的名称音）。B 的 have 虽然末尾也有字母 e，但 a 读的是短音 /æ/（音标 /hæv/），属于不遵守魔法 e 规律的著名例外，故不选 B。",
                key_point="识别符合与不符合魔法 e 的词", hint="把每个选项音标里的元音符号和对应字母名称音比一比：name /eɪ/、have /æ/。",
                avoid="看到末尾 e 不要直接选，先看音标里的元音是短音（/æ/、/ɪ/、/ʌ/）还是名称音。", family="g03-magic-identify",
            ),
            q_tf(
                "判断正误：“末尾不发音的 e 让前面元音读名称音”是一条很有用的常见规律，但不是百分之百的铁律；例如 give 和 have 虽然末尾都有 e，元音却分别读短音 /ɪ/ 和 /æ/。",
                True,
                "正确。自然拼读规则描述的是大多数情况的趋势，而不是无例外的定律。give 音标是 /gɪv/（i 读短松音 /ɪ/），have 音标是 /hæv/（a 读短音 /æ/），这两个超高频小词都是尾 e 不生效的代表例外，必须结合音标单独记牢。",
                key_point="尾 e 规律的例外意识", hint="想想 give（给）和 have（有）是不是按 /gaɪv/、/heɪv/ 读——不是！",
                avoid="给 give、have、come 贴上一张红色“例外标签”，与常规魔法 e 词分开复习。", family="g03-magic-exception",
            ),
            q_text(
                "fillBlank",
                "补全拼写：音标是 /kaɪt/，意思是“风筝”（词尾有一个不发音的字母 e，元音字母 i 读名称音 /aɪ/）。请补全拼写框架 k____e 中缺少的两个字母（也可直接写出完整单词）。",
                ["it"],
                "音标 /kaɪt/ 中开头 /k/ 对应字母 k，末尾 /t/ 对应辅音字母 t，元音 /aɪ/ 是字母 i 的名称音（由 i 加尾 e 共同拼写），末尾 e 已给出在框架右侧。因此横线处填 i 和 t 两个字母（it），完整拼写为 k-i-t-e，即 kite。填完整单词 kite 同样正确。",
                template="k____e", key_point="VCe 拼写中补全 i 和辅音 t",
                hint="横线右边已经有一个 e 了，左边只差元音字母 i 和中间的关门辅音字母 t。",
                avoid="先写 k 和 e 作为两头，中间按先 i 后 t 的顺序填 it。",
                wrong={"i": "只填 i 会拼成 k-i-e（kie），丢掉了词尾的辅音音 /t/ 和辅音字母 t；横线处要填 it。", "at": "填 at 会变成 k-a-t-e，对应读音 /keɪt/（Kate，人名凯特），其中元音是 a 的名称音 /eɪ/ 不是 /aɪ/；风筝要用字母 i 填 it。"},
                family="g03-magic-sound-to-spell",
            ),
            q_choice(
                "已知 bit（一点点）读 /bɪt/，hop（跳）读 /hɑp/ 加 e 变 hope 读 /hoʊp/。按同样规律，把 bit 末尾加 e 变成 bite 后，bite 的读音和意思应该是哪一项？",
                [
                    "还是读 /bɪt/，意思仍是“一点点”",
                    "读 /baɪt/，因为 i 的名称音是 /aɪ/，bite 的意思是“咬”",
                    "读 /bit/，因为字母 i 的名称音是 /i/",
                    "读 /beɪt/，因为字母 i 的名称音是 /eɪ/",
                ], 1,
                "bit /bɪt/（一点点）加尾 e 变成 bite，按魔法 e 规则 i 读名称音 /aɪ/，所以音标是 /baɪt/，词义变成“咬”。C 错在概念混淆：/i/ 是字母 E 的名称音，字母 I 的名称音是 /aɪ/；D 错在 /eɪ/ 是字母 A 的名称音，安不到 i 头上；A 忽略了加尾 e 后的元音变化。",
                key_point="bit→bite 推理与 i 名称音辨析", hint="问自己：26 个字母里念作 I（爱）的那个字母，音标开头是不是 /aɪ/？",
                avoid="写一张小卡片对比 I = /aɪ/、E = /i/、A = /eɪ/，做题前先扫一眼不再混。", family="g03-magic-pair",
            ),
            q_text(
                "spelling",
                "根据音标与中文词义写出英文单词：音标是 /kjut/（开头是 /k/ 滑向 /j/ 和圆唇的 /u/，末尾是 /t/），中文意思是“可爱的”，共 4 个字母，元音用字母 U 的名称音规律拼写。请写出它的正确拼写。",
                ["cute"],
                "音标 /kjut/ 中辅音 /k/ 对应字母 c（c 在元音字母 u 前发 /k/），元音是字母 U 的名称音 /ju/，词尾辅音 /t/ 对应字母 t，按 u_e 结构最后补一个不发音的 e，拼写就是 c-u-t-e，即 cute（可爱的）。",
                key_point="由 /kjut/ 推 cute 拼写", hint="发 /k/ 在字母 u 前用字母 c；要读 U 的名称音 /ju/，末尾记得带小尾巴 e。",
                avoid="写完后检查是否 4 个字母 c-u-t-e：少写最后的 e 就变成了“切、剪”（cut）。",
                wrong={"cut": "cut 读 /kʌt/，意思是“切、剪”（u 读短音 /ʌ/）；“可爱的”cute 读 /kjut/，末尾必须保留不发音的魔法 e，完整拼写 c-u-t-e。", "kyut": "这是把读音硬拆成拼音字母的写法，不是英语标准单词拼写；字母 U 的名称音在这里用字母 u（配合尾 e）表示，正确拼写是 cute。"},
                family="g03-magic-sound-to-spell",
            ),
            q_choice(
                "dive（潜水）和 give（给）两个词只差首字母 d 和 g，末尾都是 -ive，但元音读音一守规则一破例。下面哪一组音标完全正确？",
                [
                    "dive /dɪv/，give /gɪv/（两个词都读短音 /ɪ/）",
                    "dive /daɪv/，give /gaɪv/（两个词都读 /aɪ/）",
                    "dive /dɪv/，give /gaɪv/（dive 读短音，give 读长音）",
                    "dive /daɪv/（i 读名称音 /aɪ/，符合尾 e 规则），give /gɪv/（i 读短音 /ɪ/，是尾 e 的例外）",
                ], 3,
                "dive（潜水）遵守 i_e → /aɪ/ 规律，音标是 /daɪv/；give（给）是著名例外，虽然末尾也有 e，i 却读短音 /ɪ/，音标是 /gɪv/。A 错在 dive 也是规则词应读 /daɪv/；B 错在把 give 也当成规则词读了 /gaɪv/；C 恰好把一正一例外对调了。",
                key_point="dive 与 give 的守规则/破例对比", hint="这两个词要绑定成对记：潜水 dive 跳得远（/aɪ/），给 give 给得短促（/ɪ/）。",
                avoid="写两行对比：dive → /daɪv/（同 kite 元音）和 give → /gɪv/（同 sit 元音）。", family="g03-magic-exception",
            ),
            q_choice(
                "单词 house（房子）标作 /haʊs/。有人套用“尾 e 让前面元音读名称音”的规则，认为 house 应该读成 /hoʊs/。为什么这种想法不对？",
                [
                    "因为 house 里末尾 e 前面的元音部分是字母组合 ou（ou 作为一个组合整体读 /aʊ/），不属于“单个元音字母 + 单辅音 + e”的标准 V-C-e 结构，house 正确音标是 /haʊs/",
                    "因为 house 末尾的字母 e 要读出声 /ɛ/，正确读音是 /haʊsɛ/",
                    "因为 house 表示建筑物，建筑物名称一律不遵守任何发音规则",
                    "因为 house 词首的 h 不发音，所以读成 /aʊs/",
                ], 0,
                "魔法 e 的典型结构要求“一个元音字母 + 一个辅音字母 + 尾 e”（如 home 是 h-o-m-e，单个 o 加 m 加 e）。而 house 是 h-ou-s-e：元音部分是两个字母组成的组合 ou（整体发双元音 /aʊ/），不能拆出单个 o 去读它的名称音 /oʊ/，所以 house 标 /haʊs/，末尾 e 同样是不发音的。B 错在给尾 e 配音；C 用无根据的“建筑物特殊论”解释；D 错在 house 词首 h 正常发音 /h/（h 不发音是 honest 那种例外）。",
                key_point="尾 e 规则的适用边界（ou 组合）", hint="看 house 拼写：字母 o 后面紧跟的是 u，然后才是 s 和 e，o 并不是单独面对一个辅音。",
                avoid="判断 V-C-e 时先圈元音字母：如果圈出来的是 ou、ai 等双字母组合，就优先按组合音读。", family="g03-magic-concept",
            ),
        ],
        transfer=[
            q_choice(
                "便签改错情境：小明在英语课本上抄了一句话 Please write your nam here.（请把你的名字写在这里）。老师批改说 nam 这个词写漏了一个字母。应该补什么字母、为什么？",
                [
                    "在 nam 末尾补 c 改成 namc，因为名词末尾必须有 c",
                    "把 nam 改成 naem，用 ae 搭档拼写“名字”",
                    "在 nam 末尾补上不发音的字母 e，改成 name /neɪm/；因为如果只写 n-a-m，它会被当成闭音节读成短音 /næm/，无法表达读 /neɪm/ 的“名字”",
                    "不需要补字母，nam 和 name 拼写不同但读音和意思完全一样",
                ], 2,
                "“名字”name 读 /neɪm/，元音是 a 的名称音 /eɪ/，必须靠末尾的魔法 e 来实现。只写 n-a-m（nam）就是典型的 CVC 闭音节结构，按规则 a 要读短音 /æ/（/næm/），意思也不是英语里的 name。补一个不发音的 e 写成 name，读音和词义才对。",
                key_point="从拼写缺口推导补尾 e", hint="对比 nam（n-a-m）和 name（n-a-m-e）：一个闭音节短音，一个带尾 e 读 /eɪ/。",
                avoid="默写 name、time、home 时养成“写元音+辅音后回头看一眼补没补 e”的习惯。", family="g03-magic-context",
            ),
            q_text(
                "errorCorrection",
                "单词默写改错：同学想默写单词“时间”（音标 /taɪm/），结果写成了 tim（tim 读 /tɪm/，大写 Tim 是人名“蒂姆”）。请写出表示“时间”的正确英文单词拼写。",
                ["time"],
                "“时间”time 音标是 /taɪm/：首音 /t/ 用 t，元音 /aɪ/ 是字母 I 的名称音，在 V-C-e 结构中用字母 i 拼写，辅音 /m/ 用 m，最后还要补上不发音的魔法 e，合起来是 t-i-m-e。写成 tim 读的是短 i 音 /ɪ/，意思和读音都不对。",
                key_point="改正“时间”time 漏 e 拼写错误", hint="在 tim 的词尾补一个不发音的 e，i 就会从 /ɪ/ 变成 /aɪ/。",
                avoid="默写时用不同颜色笔把每个词末尾的魔法 e 描一遍（如 time 最后那个 e）。",
                wrong={"tim": "tim 是闭音节 CVC，读短音 /tɪm/（Tim 是人名蒂姆）；“时间”读 /taɪm/，末尾必须有魔法 e，正确拼写是 time。", "taim": "taim 是把双元音 /aɪ/ 直接写成字母组合 ai 的生造拼法，不是英语单词；词尾辅音 m 前这里用 i...e 结构拼写，标准写法是 time。"},
                family="g03-magic-context",
            ),
            q_choice(
                "拼写规则应用：动词 make（制作，音标 /meɪk/）要加上后缀 -ing 表示“正在制作”。英语惯例是：以不发音 e 结尾的动词加 -ing 时，先去掉词尾 e 再加 ing。正确的拼写是哪一个？",
                ["makeing", "making", "meking", "maiking"], 1,
                "make 去掉末尾不发音的 e 剩下 mak，再加 ing，正确拼写是 m-a-k-i-n-g，即 making，音标 /ˈmeɪkɪŋ/。A 的 makeing 没有去掉词尾 e，多出一个 e 字母；C 的 meking 错把元音字母 a 换成了 e（mek 读 /mɛk/ 变短音了）；D 的 maiking 硬把字母组合 ai 塞进去多出一个 i，都是常见错误拼法。",
                key_point="尾 e 动词加 -ing 去 e 规则", hint="先把 make 最后的 e 划掉，再在剩下的 mak 后面接 ing。",
                avoid="写完 -ing 形式检查有没有连着出现 e+i（makeing 里的 ei），有 e+i 相邻多半该去 e。", family="g03-magic-suffix",
            ),
            q_multi(
                "拼写策略辨析：已知 train（火车）的音标是 /treɪn/。音标只告诉我们声音 /eɪ/，却不能直接告诉我们该用哪种拼写。下面哪些知识能帮助我们确定正确拼写是 train，而不是生造的 trane 或 trayne？（多选）",
                [
                    "字母组合 ai 常出现在单词中间的辅音前（如 rain、train、wait）并读 /eɪ/，train 中 n 就在它后面",
                    "因为所有读 /eɪ/ 的词都只能写成“字母 a 加末尾 e”，所以必须写 trane",
                    "因为 trane 末尾的字母 n 在词尾永远不发音，所以 trane 就是火车",
                    "字母组合 ay 常站在单词末尾（如 day、play），而 train 的 /eɪ/ 后面还有辅音 n 收尾，所以这里用 ai 拼进 tr...n 框架成 train",
                ], [0, 3],
                "A 和 D 对，抓住了关键：音标里的双元音 /eɪ/ 有多种拼写（a_e 如 name、ai 如 train、ay 如 day、ea 如 break），选哪一种要看字母组合的位置规律——ai 多在词中辅音前，ay 多在词尾，因此 /treɪn/ 中 n 前的 /eɪ/ 用 ai 拼成 train 最标准。B 说“只能”太绝对，忽略了 ai/ay/ea 组合；C 说词尾 n 永远不发音完全错误，train 里的 n 就清清楚楚发 /n/。",
                key_point="音标到拼写时按组合位置选形", hint="看看 /eɪ/ 后面还有没有辅音字母：有 n 在词尾，选词中组合 ai。",
                avoid="不要指望音标一对一自动拼出所有字母，结合第 1 节的字母组合位置口诀选拼写。", family="g03-magic-spell-choice",
            ),
            q_text(
                "translation",
                "英译中：把句子 I hope to come home at nine. 翻译成自然、通顺的中文。（提示：hope 是“希望”，come 是“来/回到”（come home 就是“回家”的意思），home 是“家”，at nine 是“在九点钟”。）",
                ["我希望九点钟回家", "我希望九点回家", "我希望在九点钟回家", "我希望在九点回家", "我希望九点的时候回家"],
                "主语 I 是“我”，hope 是“希望”（hope to do 表示“希望做某事”），come home 是常用搭配“回家”（注意 come 是尾 e 例外词，音标 /kʌm/，o 读短音 /ʌ/，而 hope /hoʊp/ 和 home /hoʊm/ 里的 o 都按魔法 e 规律读名称音 /oʊ/），at nine 是“在九点（钟）”。整句通顺译作“我希望（在）九点钟回家”。",
                key_point="理解含尾 e 词与同句例外词的短句", hint="按“我（I）+ 希望（hope）+ 回家（come home）+ 在九点（at nine）”串起来，调整成通顺中文。",
                avoid="come home 固定理解成“回家”，不要逐字硬译成“来家”导致句子生硬；意思对且通顺即可。",
                family="g03-magic-sentence",
            ),
        ],
    ),
]

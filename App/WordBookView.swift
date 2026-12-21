import SwiftUI
import UniformTypeIdentifiers
import EnglishOSCore

struct WordBookView: View {
    @EnvironmentObject var store: AppStore
    @State private var showImporter = false

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                header
                if let session = store.wordSession {
                    WordStudySessionView(session: session)
                } else {
                    statsRow
                    dueSection
                    newSection
                    myWordsSection
                    formatHint
                }
            }
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText, .data], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first { store.selectWordImportFile(url) }
            case .failure(let error):
                store.alertMessage = "无法选择文件：\(error.localizedDescription)"
            }
        }
        .sheet(isPresented: $store.showWordImportSheet) {
            WordImportPreviewSheet().environmentObject(store)
        }
        .onAppear {
            if store.wordOverview == nil { store.refreshWordbook() }
        }
    }

    // MARK: - Header

    private var header: some View {
        PageHeader(
            title: "记单词",
            subtitle: "每天少量新词 + 到期复习：先看词或听发音回忆释义，再自评并完成一道练习。认对后按 3、7、14、30 天复查，模糊或不认识下一学习日再出现。",
            trailing: AnyView(headerActions)
        )
    }

    private var headerActions: some View {
        HStack(spacing: 10) {
            Button {
                showImporter = true
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "square.and.arrow.down").font(.system(size: 13, weight: .semibold))
                    Text("导入词表")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("wordbook.import")

            Button {
                store.toggleWordAddForm()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "plus").font(.system(size: 13, weight: .semibold))
                    Text("添加单词")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("wordbook.add")
        }
        .padding(.top, 4)
    }

    // MARK: - Stats

    private var statsRow: some View {
        let overview = store.wordOverview
        let stats = store.wordStats
        return HStack(spacing: 12) {
            WordStatCard(title: "今日新词", value: "\(overview?.newLearnedToday ?? 0) / \(overview?.dailyNewLimit ?? 10)", detail: "已学 / 每日额度", symbol: "sparkles")
            WordStatCard(title: "到期复习", value: "\(overview?.dueCount ?? 0)", detail: "今天需要复习", symbol: "arrow.triangle.2.circlepath")
            WordStatCard(title: "我的词书", value: "\(overview?.totalUserWords ?? 0)", detail: "自建词条", symbol: "book.closed")
            WordStatCard(title: "已掌握", value: "\(stats?.masteredWords ?? 0)", detail: "认读独立通过", symbol: "checkmark.seal")
        }
    }

    // MARK: - Due reviews

    private var dueSection: some View {
        let entries = store.wordOverview?.dueEntries ?? []
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("到期复习")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                if !entries.isEmpty {
                    StatusBadge(text: "\(entries.count) 个", foreground: Theme.amberText, background: Theme.amberBg)
                }
                Spacer()
                let upcoming = store.wordOverview?.upcomingCount ?? 0
                if upcoming > 0 {
                    Text("还有 \(upcoming) 个稍后到期")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            if entries.isEmpty {
                Text("今天没有到期的单词。完成新词或从「单词与词组」加入复习后，系统会按计划安排复查。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 10) {
                    ForEach(entries) { entry in
                        dueRow(entry)
                    }
                }
            }
        }
    }

    private func dueRow(_ entry: WordReviewEntry) -> some View {
        let card = entry.card
        let today = DayClock.dayKey()
        let overdue = entry.task.dueDay < today
        return HStack(spacing: 14) {
            IconTile(symbol: card.isUserWord ? "book.closed" : "book", size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(card.lemma)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if !card.phonetic.isEmpty {
                        Text(card.phonetic)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if overdue {
                        StatusBadge(text: "已逾期", foreground: Theme.amberText, background: Theme.amberBg)
                    } else {
                        StatusBadge(text: "今天到期", foreground: Theme.accent, background: Theme.mintSoft)
                    }
                }
                Text(entry.task.reason.isEmpty ? "换一种练法再认一次这个词" : entry.task.reason)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
                Text("间隔 \(entry.task.intervalDays) 天 · 到期 \(entry.task.dueDay)")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 10)
            Button {
                store.startWordStudy(wordId: card.wordId)
            } label: {
                Text("开始复习")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("wordbook.start.\(card.wordId)")
        }
        .cardStyle(padding: 16, radius: 14)
    }

    // MARK: - New words

    private var newSection: some View {
        let overview = store.wordOverview
        let cards = overview?.newCards ?? []
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("今日新词")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if let overview {
                    Text("今日已学 \(overview.newLearnedToday)/\(overview.dailyNewLimit)，剩余新词 \(overview.totalNewWords) 个")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            if cards.isEmpty {
                Text(newEmptyHint)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 10) {
                    ForEach(cards) { card in
                        newRow(card)
                    }
                }
            }
        }
    }

    private var newEmptyHint: String {
        guard let overview = store.wordOverview else { return "正在整理词书…" }
        if overview.totalUserWords == 0 {
            return "还没有自己的词书。点右上角「导入词表」选择 CSV/TSV，或点「添加单词」手动录入；教材词卡可以在「单词与词组」查词后加入复习。"
        }
        if overview.totalNewWords > 0 && overview.newLearnedToday >= overview.dailyNewLimit {
            return "今天的新词额度已完成，剩余 \(overview.totalNewWords) 个新词会在明天继续。"
        }
        return "词书里的词都已学过，到期后会自动出现在复习里。"
    }

    private func newRow(_ card: WordStudyCard) -> some View {
        HStack(spacing: 14) {
            IconTile(symbol: "sparkles", size: 40, tint: Theme.accentStrong, fill: Theme.mintSoft)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(card.lemma)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if !card.pos.isEmpty {
                        Text(card.pos)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Theme.mintSoft)
                            .clipShape(Capsule())
                    }
                }
                Text(card.phonetic.isEmpty ? "本机合成语音朗读" : card.phonetic)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 10)
            Button {
                store.startWordStudy(wordId: card.wordId)
            } label: {
                Text("开始学习")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("wordbook.start.\(card.wordId)")
        }
        .cardStyle(padding: 16, radius: 14)
    }

    // MARK: - My words

    private var myWordsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("我的词书")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Text("\(store.wordUserWords.count) 个词条")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
            }
            if store.wordAddVisible {
                addWordForm
            }
            if store.wordUserWords.isEmpty {
                if !store.wordAddVisible {
                    Text("还没有添加自己的单词。支持导入 CSV/TSV 词表，也可以手动添加单词、音标、释义和例句。")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(store.wordUserWords) { word in
                        userWordRow(word)
                    }
                }
            }
        }
    }

    private func userWordRow(_ word: UserWordRow) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconTile(symbol: "book.closed", size: 34)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(word.lemma)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if !word.phonetic.isEmpty {
                        Text(word.phonetic)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if !word.pos.isEmpty {
                        Text(word.pos)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
                Text(word.meaning)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                if !word.example.isEmpty {
                    Text(word.exampleZh.isEmpty ? word.example : "\(word.example)  \(word.exampleZh)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 8)
            Button("移除") { store.removeUserWord(word.wordId) }
                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                .accessibilityIdentifier("wordbook.remove.\(word.wordId)")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var addWordForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("添加单词到我的词书")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 10) {
                wordField("单词（必填）", text: $store.wordAddLemma, id: "wordbook.add.lemma")
                wordField("音标（可选，如 /ˈwɑːndər/）", text: $store.wordAddPhonetic, id: "wordbook.add.phonetic")
                wordField("词性（可选，如 v. / n.）", text: $store.wordAddPos, id: "wordbook.add.pos")
            }
            wordField("中文释义（必填）", text: $store.wordAddMeaning, id: "wordbook.add.meaning")
            HStack(spacing: 10) {
                wordField("例句（可选）", text: $store.wordAddExample, id: "wordbook.add.example")
                wordField("例句翻译（可选）", text: $store.wordAddExampleZh, id: "wordbook.add.exampleZh")
            }
            if let error = store.wordAddError {
                Text(error)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.danger)
                    .accessibilityIdentifier("wordbook.add.error")
            }
            HStack(spacing: 10) {
                Button("保存到词书") { store.submitWordAdd() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("wordbook.add.save")
                Button("取消") { store.toggleWordAddForm() }
                    .buttonStyle(SecondaryButtonStyle())
                Spacer()
            }
        }
        .cardStyle(padding: 16, radius: 14, fill: Theme.cardMuted)
    }

    private func wordField(_ placeholder: String, text: Binding<String>, id: String) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Theme.border, lineWidth: 1))
            .accessibilityIdentifier(id)
    }

    private var formatHint: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("导入格式说明")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            Text("支持 CSV 或 TSV，推荐带表头：word,phonetic,meaning,example,translation（可加 pos）。至少填写 word 和 meaning。无表头时：2 列按「单词,释义」，3 列及以上按 word,phonetic,meaning,example,translation 顺序。与词书、教材重复的行和格式有误的行会在预览里标出并跳过，不会写入。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct WordStatCard: View {
    let title: String
    let value: String
    let detail: String
    let symbol: String

    var body: some View {
        HStack(spacing: 12) {
            IconTile(symbol: symbol, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}

// MARK: - Study session

struct WordStudySessionView: View {
    @EnvironmentObject var store: AppStore
    let session: WordSessionState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            sessionHeader
            switch session.phase {
            case .front:
                frontView
            case .quiz:
                quizView
            case .result:
                resultView
            }
        }
        .cardStyle(padding: 24, radius: 18)
    }

    private var card: WordStudyCard { session.start.card }

    private var sessionHeader: some View {
        HStack(spacing: 10) {
            Button {
                store.finishWordSession()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                    Text("返回单词列表")
                }
            }
            .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            .accessibilityIdentifier("wordbook.session.back")
            Spacer()
            StatusBadge(text: session.start.isNew ? "新词" : "复习", foreground: Theme.accent, background: Theme.mintSoft)
            StatusBadge(text: session.start.mode.displayName, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
        }
    }

    private var wordHeader: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(card.lemma)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    if !card.phonetic.isEmpty {
                        Text(card.phonetic)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if !card.pos.isEmpty {
                        Text(card.pos)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Theme.mintSoft)
                            .clipShape(Capsule())
                    }
                }
            }
            Spacer()
            Button {
                store.wordPlay(card)
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "speaker.wave.2").font(.system(size: 13, weight: .semibold))
                    Text(card.audioId == nil ? "朗读（本机合成）" : "听发音")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("wordbook.play")
        }
    }

    private var frontView: some View {
        VStack(alignment: .leading, spacing: 18) {
            wordHeader
            Rectangle().fill(Theme.border).frame(height: 1)
            Text("你还记得这个词的意思吗？")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Text("先在心里回忆释义。选「认识」会再做一道小题确认；选「模糊」或「不认识」会直接查看答案，并在下一学习日再出现。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                Button("认识") { store.wordRate("know") }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("wordbook.rate.know")
                Button("模糊") { store.wordRate("fuzzy") }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("wordbook.rate.fuzzy")
                Button("不认识") { store.wordRate("unknown") }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("wordbook.rate.unknown")
            }
        }
    }

    private var quizView: some View {
        VStack(alignment: .leading, spacing: 18) {
            if session.start.mode == .recognition {
                recognitionQuiz
            } else {
                spellingQuiz
            }
        }
    }

    private var recognitionQuiz: some View {
        VStack(alignment: .leading, spacing: 16) {
            wordHeader
            Text("选出正确的中文释义")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            VStack(spacing: 10) {
                ForEach(Array(session.start.options.enumerated()), id: \.offset) { index, option in
                    Button {
                        store.wordSelectOption(index)
                    } label: {
                        HStack(spacing: 12) {
                            Text(optionLetter(index))
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 26, height: 26)
                                .background(Theme.mintSoft)
                                .clipShape(Circle())
                            Text(option)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("wordbook.option.\(index)")
                }
            }
            Text("这道题用于确认你真的认识它：选错会记为待复练，下一学习日再试。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    private func optionLetter(_ index: Int) -> String {
        String(UnicodeScalar(65 + index)!)
    }

    private var spellingQuiz: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(card.meaning)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if !card.phonetic.isEmpty {
                    Text(card.phonetic)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            Text("根据中文释义拼出英文单词")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 10) {
                TextField("输入英文单词", text: Binding(get: { store.wordSession?.spellingInput ?? "" }, set: { store.wordSetSpellingInput($0) }))
                    .textFieldStyle(.plain)
                    .font(.system(size: 18, weight: .semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(session.inputError == nil ? Theme.border : Theme.danger.opacity(0.6), lineWidth: 1))
                    .onSubmit { store.wordSubmitSpelling() }
                    .accessibilityIdentifier("wordbook.spelling")
                Button("提交") { store.wordSubmitSpelling() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("wordbook.spelling.submit")
            }
            if let error = session.inputError {
                Text(error)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.danger)
                    .accessibilityIdentifier("wordbook.spelling.error")
            }
            Text("不区分大小写和多余空格。拼错会记为待复练，下一学习日再试。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    @ViewBuilder
    private var resultView: some View {
        if let outcome = session.outcome {
            let positive = outcome.classification == .independent
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    StatusBadge(
                        text: positive ? "独立完成" : "待复练",
                        foreground: positive ? Theme.greenText : Theme.amberText,
                        background: positive ? Theme.greenSoft : Theme.amberBg
                    )
                    if outcome.selfRating == "know" {
                        StatusBadge(text: outcome.mode.displayName, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                    } else {
                        StatusBadge(text: outcome.selfRating == "fuzzy" ? "自评：模糊" : "自评：不认识", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                    }
                }
                Text(outcome.headline)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("wordbook.result.headline")
                Text(outcome.body)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(outcome.card.lemma)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Theme.textPrimary)
                        if !outcome.card.phonetic.isEmpty {
                            Text(outcome.card.phonetic)
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                        Button {
                            store.wordPlay(outcome.card)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "speaker.wave.2").font(.system(size: 12, weight: .semibold))
                                Text(outcome.card.audioId == nil ? "朗读" : "听发音")
                            }
                        }
                        .buttonStyle(LinkButtonStyle())
                    }
                    Text(outcome.card.meaning)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if !outcome.card.example.isEmpty {
                        Text(outcome.card.example)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                        if !outcome.card.exampleZh.isEmpty {
                            Text(outcome.card.exampleZh)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    if outcome.correct == false, outcome.mode == .spelling {
                        Text("你的拼写：\(outcome.answer)")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.amberText)
                    }
                    if let due = outcome.nextDueDay, positive {
                        Text("下次复习：\(due)（间隔 \(outcome.intervalDays) 天）")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(padding: 16, radius: 14, fill: Theme.cardMuted)

                HStack(spacing: 12) {
                    Button("完成，返回列表") { store.finishWordSession() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("wordbook.result.finish")
                }
            }
        }
    }
}

// MARK: - Import preview sheet

struct WordImportPreviewSheet: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("导入词表预览")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if !store.wordImportSourceName.isEmpty {
                        Text(store.wordImportSourceName)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                Spacer()
                Button("关闭") { store.cancelWordImport() }
                    .buttonStyle(SecondaryButtonStyle())
            }
            if let preview = store.wordImportPreview {
                HStack(spacing: 10) {
                    StatusBadge(text: "可导入 \(preview.newCount)", foreground: Theme.greenText, background: Theme.greenSoft)
                    StatusBadge(text: "跳过 \(preview.duplicateCount + preview.invalidCount)", foreground: Theme.amberText, background: Theme.amberBg)
                    StatusBadge(text: "共 \(preview.totalRows) 行", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                }
                Text("确认后只写入标记为「可导入」的词条；教材已收录的词可在「单词与词组」里加入复习。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                Rectangle().fill(Theme.border).frame(height: 1)
                if preview.rows.isEmpty {
                    Text("没有解析到词条。").font(.system(size: 14)).foregroundStyle(Theme.textSecondary)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(preview.rows) { row in
                                previewRow(row)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
                Rectangle().fill(Theme.border).frame(height: 1)
                HStack(spacing: 10) {
                    Text("格式：CSV/TSV，列顺序 word,phonetic,meaning,example,translation，可加表头")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.textTertiary)
                    Spacer()
                    Button("取消") { store.cancelWordImport() }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("确认导入 \(preview.newCount) 个新词") { store.confirmWordImport() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(preview.newCount == 0)
                        .opacity(preview.newCount == 0 ? 0.55 : 1)
                        .accessibilityIdentifier("wordbook.import.confirm")
                }
            }
        }
        .padding(24)
        .frame(width: 740, height: 540)
        .background(Theme.card)
    }

    private func previewRow(_ row: WordImportRow) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("第 \(row.line) 行")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 54, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(row.lemma.isEmpty ? "（缺少单词）" : row.lemma)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if !row.phonetic.isEmpty {
                        Text(row.phonetic).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    }
                }
                Text(row.meaning.isEmpty ? "（缺少释义）" : row.meaning)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
                if !row.note.isEmpty && row.status != .new {
                    Text(row.note)
                        .font(.system(size: 11))
                        .foregroundStyle(row.status == .invalid ? Theme.danger : Theme.amberText)
                }
            }
            Spacer(minLength: 8)
            StatusBadge(text: row.status.label, foreground: badgeColor(row.status), background: badgeBg(row.status))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func badgeColor(_ status: WordImportStatus) -> Color {
        switch status {
        case .new: return Theme.greenText
        case .invalid: return Theme.danger
        default: return Theme.amberText
        }
    }

    private func badgeBg(_ status: WordImportStatus) -> Color {
        switch status {
        case .new: return Theme.greenSoft
        case .invalid: return Theme.amberBg
        default: return Theme.amberBg
        }
    }
}

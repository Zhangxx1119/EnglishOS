import SwiftUI
import EnglishOSCore

struct DictionaryView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                searchField
                if let result = store.lookupResult, !result.normalized.isEmpty {
                    resultContent(result)
                } else {
                    landingView
                }
            }
        }
    }

    private var searchBinding: Binding<String> {
        Binding(get: { store.lookupQuery }, set: { store.setDictionaryQuery($0) })
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.accent)
            TextField("输入英文单词、变形、中文释义或词组，例如 checked、检查、check the logs", text: searchBinding)
                .textFieldStyle(.plain)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityIdentifier("dictionary.search")
            if !store.lookupQuery.isEmpty {
                Button {
                    store.setDictionaryQuery("")
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.textTertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清空查询")
            }
            Text("本机词典")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accent)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    // MARK: - Landing

    private var landingView: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top, spacing: 16) {
                IconTile(symbol: "book", size: 48)
                VStack(alignment: .leading, spacing: 6) {
                    Text("离线查词，不发送任何查询")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("支持英文原形、常用变形、中文释义关键词和多词短语；优先匹配当前课程义项。查不到的词可以加入待查清单，不会自动上传。")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 10) {
                Text("试试：").font(.system(size: 13)).foregroundStyle(Theme.textTertiary)
                exampleChip("checked")
                exampleChip("检查")
                exampleChip("check the logs")
                exampleChip("进度")
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            favoritesSection
            pendingSection
        }
        .padding(.top, 4)
    }

    private func exampleChip(_ text: String) -> some View {
        Button {
            store.setDictionaryQuery(text)
        } label: {
            Text(text)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.mintSoft)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("收藏的词卡")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.favorites.isEmpty {
                Text("还没有收藏。查到一个词后点「收藏」，相同词义会合并来源，不同词义分别保留。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.favorites) { fav in
                        Button {
                            store.openFavorite(fav)
                        } label: {
                            HStack(spacing: 12) {
                                IconTile(symbol: fav.kind == "word" ? "book" : "text.quote", size: 34)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(fav.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                                    Text(fav.subtitle).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                                }
                                Spacer()
                                if let lesson = fav.sourceLesson {
                                    Text(lesson).font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                                }
                                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.textTertiary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Theme.cardMuted)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var pendingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("待查清单")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.pendingLookups.isEmpty {
                Text("本机词典没收录的词会先放在这里，等扩展词典包补齐。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.pendingLookups) { item in
                        HStack(spacing: 10) {
                            Image(systemName: "questionmark.circle").foregroundStyle(Theme.amberText)
                            Text(item.query).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Button("再查一次") { store.setDictionaryQuery(item.query) }
                                .buttonStyle(LinkButtonStyle())
                            Button("移除") { store.dictionaryRemovePending(id: item.id) }
                                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
            }
        }
    }

    // MARK: - Result

    @ViewBuilder
    private func resultContent(_ result: DictionaryLookupResult) -> some View {
        if let word = result.entries.first {
            VStack(alignment: .leading, spacing: 18) {
                if let explanation = result.formExplanation {
                    Text(explanation)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                        .accessibilityIdentifier("dictionary.formExplanation")
                }
                HStack(alignment: .top, spacing: 24) {
                    VStack(alignment: .leading, spacing: 20) {
                        headwordSection(word)
                        meaningSection(word)
                        if !word.phrases.isEmpty {
                            phraseSection(word)
                        }
                        if !word.examples.isEmpty {
                            exampleSection(word)
                        }
                        sourceLine(word)
                        actionRow(word)
                        noteRow(word)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    masteryPanel(word)
                }
                if result.entries.count > 1 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("其他相关词条").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textTertiary)
                        ForEach(result.entries.dropFirst()) { other in
                            Button {
                                store.setDictionaryQuery(other.lemma)
                            } label: {
                                HStack(spacing: 8) {
                                    Text(other.lemma).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.accent)
                                    Text(other.meanings.first?.cn ?? "").font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                                    Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(Theme.textTertiary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if result.entries.count == 1, !result.sentenceMatches.isEmpty {
                    sentenceMatchesSection(result.sentenceMatches)
                }
            }
        } else if !result.phrases.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(result.phrases) { phrase in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(phrase.text).font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.textPrimary)
                        Text(phrase.cn).font(.system(size: 15)).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        } else {
            emptyResult(result)
        }
    }

    private func headwordSection(_ word: WordEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 14) {
                Text(word.lemma)
                    .font(.system(size: 46, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                if !word.pos.isEmpty && word.pos != "待完善" {
                    Text(word.pos)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Theme.mintSoft)
                        .clipShape(Capsule())
                }
                if word.reviewStatus != nil && word.reviewStatus != "published" {
                    StatusBadge(text: word.reviewStatus ?? "待完善", foreground: Theme.amberText, background: Theme.amberBg)
                }
                Spacer()
                Button {
                    store.dictionaryPlayWord()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: store.audio.isPlaying && store.audio.activeToken == "dict.word.\(word.id)" ? "speaker.wave.2.fill" : "speaker.wave.2")
                            .font(.system(size: 13, weight: .semibold))
                        Text("听发音")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("dictionary.playWord")
            }
            HStack(spacing: 12) {
                if word.ipaUs.isEmpty {
                    Text("音标待补齐").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.amberText)
                } else {
                    Text(word.ipaUs)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                }
                if let uk = word.ipaUk, !uk.isEmpty {
                    Text("英 \(uk)").font(.system(size: 13)).foregroundStyle(Theme.textTertiary)
                }
                if !word.forms.isEmpty {
                    Text("变形：" + word.forms.map { "\($0.form)（\($0.label)）" }.joined(separator: " · "))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                        .lineLimit(2)
                }
            }
        }
    }

    private func meaningSection(_ word: WordEntry) -> some View {
        let selectedId = store.dictionarySelectedMeaningID ?? word.meanings.first { $0.isPrimary }?.id ?? word.meanings.first?.id
        return VStack(alignment: .leading, spacing: 8) {
            ForEach(word.meanings) { meaning in
                let selected = meaning.id == selectedId
                Button {
                    store.dictionarySelectMeaning(meaning.id)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                            .font(.system(size: 14))
                            .foregroundStyle(selected ? Theme.accent : Theme.textTertiary)
                            .padding(.top, 2)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                if !meaning.pos.isEmpty {
                                    Text(meaning.pos)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(meaning.pos == "待完善" ? Theme.amberText : Theme.accent)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(meaning.pos == "待完善" ? Theme.amberBg : Theme.mintSoft)
                                        .clipShape(Capsule())
                                }
                                Text(meaning.cn)
                                    .font(.system(size: selected ? 22 : 16, weight: selected ? .bold : .medium))
                                    .foregroundStyle(Theme.textPrimary)
                                    .multilineTextAlignment(.leading)
                                if let status = meaning.reviewStatus, status != "published" {
                                    StatusBadge(text: status, foreground: Theme.amberText, background: Theme.amberBg)
                                }
                            }
                            if !meaning.enGloss.isEmpty {
                                Text(meaning.enGloss).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                            }
                            Text(selected ? "当前选中：收藏、笔记、加入复习与掌握度都跟随这个义项" : "点击选择这个义项")
                                .font(.system(size: 11))
                                .foregroundStyle(selected ? Theme.accent : Theme.textTertiary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(selected ? Theme.selection : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("dictionary.meaning.\(meaning.id)")
            }
        }
    }

    private func phraseSection(_ word: WordEntry) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(word.phrases) { phrase in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(phrase.text)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Theme.accentStrong)
                    Text(phrase.cn)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
    }

    private func exampleSection(_ word: WordEntry) -> some View {
        let first = word.examples[0]
        let rest = Array(word.examples.dropFirst())
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("课堂例句")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textTertiary)
                    Spacer()
                    Button {
                        store.dictionaryPlayExample(first)
                    } label: {
                        Image(systemName: store.audio.isPlaying && store.audio.activeToken == "dict.ex.\(first.sentenceId)" ? "speaker.wave.2.fill" : "speaker.wave.2")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 30, height: 26)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("播放例句")
                }
                Text(first.en)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(first.zh)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .softCard(padding: 18, radius: 14, fill: Theme.cardMuted)

            if !rest.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("更多例句").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textTertiary)
                    ForEach(rest.prefix(3), id: \.sentenceId) { example in
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(example.en).font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.textPrimary)
                                Text(example.zh).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                            }
                            Spacer()
                            Button {
                                store.dictionaryPlayExample(example)
                            } label: {
                                Image(systemName: "speaker.wave.2").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func sourceText(_ word: WordEntry) -> String {
        if word.id.hasPrefix("uw.") { return "我的词书 · 本机导入" }
        let packs = word.sourcePackIds.isEmpty ? (word.sourceLessonId ?? "B01") : word.sourcePackIds.joined(separator: "、")
        let status = (word.reviewStatus == nil || word.reviewStatus == "published") ? "" : " · \(word.reviewStatus!)"
        return "\(packs)\(status) · 已安装"
    }

    private func sourceLine(_ word: WordEntry) -> some View {
        HStack(spacing: 6) {
            Text("来源")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
            Text(sourceText(word))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
        }
    }

    private func actionRow(_ word: WordEntry) -> some View {
        let inReview = store.dictionaryMeaningInReview
        let fav = store.dictionaryMeaningFavorite
        return HStack(spacing: 12) {
            if let ctx = store.dictionaryReturnContext {
                Button {
                    ctx.back()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                        Text(ctx.label)
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("dictionary.back")
            }
            if inReview {
                Button {
                    store.dictionaryRemoveReview()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .bold))
                        Text("已加入复习")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            } else {
                Button {
                    store.dictionaryAddReview()
                } label: {
                    Text("加入复习")
                }
                .buttonStyle(store.dictionaryReturnContext == nil ? AnyButtonStyle(PrimaryButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .accessibilityIdentifier("dictionary.addReview")
            }
            Button {
                store.dictionaryToggleFavorite()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: fav ? "star.fill" : "star").font(.system(size: 12, weight: .semibold))
                    Text(fav ? "已收藏" : "收藏")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            Spacer()
        }
    }

    private func noteRow(_ word: WordEntry) -> some View {
        HStack(spacing: 10) {
            TextField("给这个词记一条笔记（只保存在本机）…", text: $store.dictionaryNote)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onSubmit { store.saveDictionaryNote() }
            Button("保存笔记") { store.saveDictionaryNote() }
                .buttonStyle(SecondaryButtonStyle())
        }
    }

    private func masteryPanel(_ word: WordEntry) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("这个词，我会了吗？")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            VStack(spacing: 0) {
                ForEach(Array(Ability.wordMasteryOrder.enumerated()), id: \.element) { index, ability in
                    let row = store.dictionaryWordMastery[ability]
                    let level = row?.level ?? .unseen
                    HStack {
                        Text(ability.masteryLabel)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        Text(level.label(for: ability))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(level.isPositive ? Theme.greenText : (level.isWarning ? Theme.amberText : Theme.textSecondary))
                    }
                    .padding(.vertical, 11)
                    if index < Ability.wordMasteryOrder.count - 1 {
                        Rectangle().fill(Theme.border).frame(height: 1)
                    }
                }
            }
            Text(masteryHint)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                store.navigate(to: .report)
            } label: {
                HStack(spacing: 3) {
                    Spacer()
                    Text("查看学习报告")
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(LinkButtonStyle())
        }
        .frame(width: 300, alignment: .leading)
        .softCard(padding: 20, radius: 18, fill: Theme.cardMuted)
    }

    private var masteryHint: String {
        let rows = store.dictionaryWordMastery.values.sorted { $0.independentCount + $0.assistedCount > $1.independentCount + $1.assistedCount }
        if let row = rows.first(where: { $0.level == .needsRetrain || $0.level == .needsHelp }), !row.reason.isEmpty {
            return "下次：\(row.reason)"
        }
        if let row = rows.first, !row.reason.isEmpty {
            return "下次：\(row.reason)"
        }
        return "下次试试在「记单词」里复习这个词。加入复习后会按计划安排练习。"
    }

    private func sentenceMatchesSection(_ matches: [WordExampleInfo]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("例句里也出现了")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            ForEach(matches, id: \.sentenceId) { match in
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(match.en).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                        Text(match.zh).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    }
                    Spacer()
                    Button {
                        store.dictionaryPlayExample(match)
                    } label: {
                        Image(systemName: "speaker.wave.2").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private func emptyResult(_ result: DictionaryLookupResult) -> some View {
        let normalizedQuery = store.lookupQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let alreadyPending = store.pendingLookups.contains { $0.query == normalizedQuery }
        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 14) {
                IconTile(symbol: "questionmark.circle", size: 44, tint: Theme.amberText, fill: Theme.amberBg)
                VStack(alignment: .leading, spacing: 5) {
                    Text("本机词典还没有收录「\(result.normalized)」")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("没有向外部发送任何查询。可以把它加入待查清单，等扩展词典包补齐；当前课程已装内容不受影响。")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack(spacing: 10) {
                Button(alreadyPending ? "已在待查清单" : "加入待查清单") { store.dictionaryAddPending() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(alreadyPending)
                    .opacity(alreadyPending ? 0.55 : 1)
                    .accessibilityIdentifier("dictionary.addPending")
                Button("加入我的词书") { store.beginAddWordFromDictionary(normalizedQuery) }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("dictionary.addToWordbook")
                if !result.suggestions.isEmpty {
                    Text("近似词：").font(.system(size: 13)).foregroundStyle(Theme.textTertiary)
                    ForEach(result.suggestions.prefix(5), id: \.self) { suggestion in
                        exampleChip(suggestion)
                    }
                }
            }
            if !result.sentenceMatches.isEmpty {
                sentenceMatchesSection(result.sentenceMatches)
            }
            if !store.pendingLookups.isEmpty {
                Rectangle().fill(Theme.border).frame(height: 1)
                pendingSection
            }
        }
        .padding(.top, 6)
    }
}

struct AnyButtonStyle: ButtonStyle {
    private let makeBodyClosure: (Configuration) -> AnyView

    init<S: ButtonStyle>(_ style: S) {
        makeBodyClosure = { configuration in AnyView(style.makeBody(configuration: configuration)) }
    }

    func makeBody(configuration: Configuration) -> some View {
        makeBodyClosure(configuration)
    }
}

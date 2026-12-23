import SwiftUI
import AppKit
import UniformTypeIdentifiers
import EnglishOSCore

func formatBytes(_ bytes: Int64) -> String {
    let formatter = ByteCountFormatter()
    formatter.countStyle = .file
    formatter.allowedUnits = [.useKB, .useMB, .useGB]
    return formatter.string(fromByteCount: max(0, bytes))
}

func formatCost(_ value: Double) -> String {
    if value == 0 { return "0.00" }
    if abs(value) < 0.01 { return String(format: "%.4f", value) }
    return String(format: "%.2f", value)
}

func formatDate(_ timestamp: Double) -> String {
    let date = Date(timeIntervalSince1970: timestamp)
    let f = DateFormatter()
    f.locale = Locale(identifier: "zh_CN")
    f.dateFormat = "M月d日 HH:mm"
    return f.string(from: date)
}

let eospackContentType: UTType = UTType(filenameExtension: "eospack") ?? .data
let englishBackupContentType: UTType = UTType(filenameExtension: "englishbackup") ?? .data

// MARK: - Resource Center (离线准备)

struct ResourceCenterView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                header
                if let offline = store.offline {
                    banner(offline)
                    checklist(offline)
                    bottomBar(offline)
                    Divider().padding(.vertical, 6)
                    packManagement
                    if let message = store.resourceMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.greenText)
                            Text(message).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textPrimary)
                            Spacer()
                        }
                        .softCard(padding: 12, radius: 12, fill: Theme.greenSoft)
                    }
                } else {
                    ProgressView("正在检查离线材料…").padding(.top, 30)
                }
            }
        }
        .fileImporter(isPresented: $store.showPackImporter, allowedContentTypes: [eospackContentType, .zip, .data], allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls):
                store.importPacks(from: urls)
            case .failure(let error):
                store.alertMessage = "无法选择文件：\(error.localizedDescription)"
            }
        }
    }

    private var header: some View {
        PageHeader(
            title: store.offline?.headline ?? "接下来 7 天，离线能学吗？",
            subtitle: "已检查课程和到期复习所需的本地文件。只有必需教材、语音和复习材料齐全，才显示可以离线学习。"
        )
    }

    private func banner(_ offline: OfflineReadiness) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: offline.bannerIsWarning ? "exclamationmark.circle" : "checkmark.circle.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(offline.bannerIsWarning ? Theme.amberText : Theme.greenText)
            VStack(alignment: .leading, spacing: 4) {
                Text(offline.bannerTitle)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityIdentifier("resources.bannerTitle")
                Text(offline.bannerDetail)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            Button {
                store.showPackImporter = true
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "folder").font(.system(size: 13, weight: .semibold))
                    Text("导入本地资源包（可多选）")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(!store.canChangePacks)
            .accessibilityIdentifier("resources.importPack")
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(offline.bannerIsWarning ? Theme.amberBg : Theme.greenSoft)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(offline.bannerIsWarning ? Theme.amberBorder : Theme.border, lineWidth: 1))
    }

    private func checklist(_ offline: OfflineReadiness) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("检查清单")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("本机可用空间 \(formatBytes(offline.availableBytes))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            .padding(.bottom, 10)
            ForEach(Array(offline.items.enumerated()), id: \.element.id) { index, item in
                itemRow(item)
                if index < offline.items.count - 1 {
                    Rectangle().fill(Theme.border).frame(height: 1)
                }
            }
        }
    }

    private func itemRow(_ item: OfflineItem) -> some View {
        HStack(spacing: 14) {
            Image(systemName: item.symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(statusColor(item.status))
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(item.detail)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            Text(statusLabel(item.status))
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(statusColor(item.status))
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.vertical, 14)
    }

    private func statusLabel(_ status: OfflineItemStatus) -> String {
        switch status {
        case .ready: return "已就绪"
        case .needsRepair: return "需修复"
        case .notInstalled: return "未安装"
        case .optional: return "可选"
        }
    }

    private func statusColor(_ status: OfflineItemStatus) -> Color {
        switch status {
        case .ready: return Theme.greenText
        case .needsRepair: return Theme.amberText
        case .notInstalled: return Theme.textTertiary
        case .optional: return Theme.textSecondary
        }
    }

    private func bottomBar(_ offline: OfflineReadiness) -> some View {
        HStack(spacing: 12) {
            Button {
                store.goToRoot(.today)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill").font(.system(size: 11, weight: .bold))
                    Text("先学已有课程")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            Text("已安装 \(offline.installedTopicCount)/\(offline.totalTopicCount) 个主题 · 已装资源占用 \(formatBytes(offline.usedBytes))")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Button {
                store.navigate(to: .models)
            } label: {
                HStack(spacing: 3) {
                    Text("检查本机 AI")
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(LinkButtonStyle())
        }
    }

    private var packManagement: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("资源包管理")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("教材只读并按版本切换；更新、回退或修复只切换课包快照，不会覆盖笔记、历史和复习日期。每个资源包显示类型、版本、依赖、缺失项、可用更新、回退以及卸载影响；内置起步包、词典包与首周课程包可从应用安装包修复。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            week1AudioCoverageCard
            VStack(spacing: 8) {
                ForEach(store.packResourceInfos) { pack in
                    packRow(pack)
                }
            }
        }
    }

    @ViewBuilder
    private var week1AudioCoverageCard: some View {
        if let coverage = store.week1AudioCoverage, coverage.totalWords > 0 {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text("首周词头发音覆盖")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(
                        text: "\(coverage.wordAvailable)/\(coverage.totalWords) 词头 · \(coverage.exampleAvailable)/\(coverage.totalExamples) 例句",
                        foreground: coverage.isComplete ? Theme.greenText : Theme.amberText,
                        background: coverage.isComplete ? Theme.greenSoft : Theme.amberBg
                    )
                    Spacer()
                }
                Text("词头与例句发音分别计数，例句播放不会算作词头播放。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                if coverage.isComplete {
                    Text("首周 60/60 词头与 60/60 例句音频齐全（需离线实播确认）。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.greenText)
                } else {
                    Text("缺少 \(coverage.missingWordCount) 个词头发音，按来源课包分组：")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.amberText)
                    ForEach(coverage.missingGroups) { group in
                        HStack(alignment: .top, spacing: 8) {
                            Text(group.pack)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 44, alignment: .leading)
                            Text("\(group.words.count) 词：\(group.words.joined(separator: "、"))")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityIdentifier("resources.week1Audio.\(group.pack)")
                    }
                    HStack(spacing: 8) {
                        Button("导入本地资源包补装（B02–B08 / B15）") { store.showPackImporter = true }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("resources.week1Audio.import")
                        Text("补装失败会保留现有课包与进度；无需复制词条到其他包。")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func packRow(_ pack: PackResourceInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                IconTile(symbol: pack.typeLabel == "词典资源" ? "character.book.closed" : (pack.typeLabel == "首周课程" ? "calendar.badge.clock" : "shippingbox"), size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text("\(pack.packId) · 版本 \(pack.packVersion)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        StatusBadge(text: pack.typeLabel, foreground: Theme.accent, background: Theme.mintSoft)
                        if pack.updateAvailable {
                            StatusBadge(text: "可更新至 \(pack.bundledVersion ?? "")", foreground: Theme.amberText, background: Theme.amberBg)
                        }
                        if !pack.missingDependencies.isEmpty {
                            StatusBadge(text: "缺失依赖 \(pack.missingDependencies.joined(separator: "、"))", foreground: Theme.danger, background: Theme.danger.opacity(0.12))
                        }
                    }
                    Text("第 \(pack.generation) 代 · \(pack.status == "active" ? "当前活动" : (pack.status == "previous" ? "上一代（回退前校验）" : pack.status)) · \(formatBytes(pack.resourceBytes))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                if pack.rollbackAvailable {
                    Button("回退到此版本") { store.rollbackPack(packId: pack.packId) }
                        .buttonStyle(SecondaryButtonStyle())
                        .disabled(!store.canChangePacks)
                        .accessibilityIdentifier("resources.rollback.\(pack.packId).\(pack.generation)")
                }
                if pack.status == "active" {
                    if pack.isBuiltin {
                        Button(pack.updateAvailable ? "更新内置包" : "修复内置包") { store.repairBundledPack(packId: pack.packId) }
                            .buttonStyle(SecondaryButtonStyle())
                            .disabled(!store.canChangePacks)
                            .accessibilityIdentifier("resources.repair.\(pack.packId)")
                    }
                    Button("查看系统课程") { store.navigate(to: .courses) }
                        .buttonStyle(LinkButtonStyle())
                }
            }
            Text("依赖：\(pack.dependenciesText)")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            Text(pack.uninstallImpact)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Models & Permissions

struct ModelsPermissionsView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAdvanced = false

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                PageHeader(title: "模型与权限", subtitle: "已选择\(store.mode.displayName)。以下能力均按当前设备的状态显示。")
                onlyLocalCard
                modeSection
                capabilitySection
                advancedSection
                bottomBar
            }
        }
    }

    private var onlyLocalCard: some View {
        HStack(spacing: 14) {
            IconTile(symbol: "lock", size: 44)
            VStack(alignment: .leading, spacing: 4) {
                Text("仅本机")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("禁止外部请求、后台下载和在线更新检查。开启时停止本机以外的全部网络活动，并作废已发出的授权。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Toggle("", isOn: Binding(get: { store.onlyLocal }, set: { store.setOnlyLocal($0) }))
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(Theme.accent)
                .accessibilityIdentifier("models.onlyLocal")
        }
        .padding(20)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("运行模式")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 12) {
                ForEach(RunMode.allCases, id: \.self) { mode in
                    modeCard(mode)
                }
            }
        }
    }

    private func modeCard(_ mode: RunMode) -> some View {
        let selected = store.mode == mode
        let caps = store.capabilities
        let caption: String
        switch mode {
        case .basic:
            caption = "内置教材与录音回放"
        case .localAI:
            if caps?.localModelReady == true { caption = "模型已在本机就绪" } else { caption = "本机模型未就绪 · 使用内置课堂" }
        case .onlineAI:
            if store.onlyLocal { caption = "仅本机已开启，当前不可用" } else if caps?.onlineConfigured == true && caps?.onlineAuthorized == true { caption = "已授权，可按任务调用" } else { caption = "未配置或未授权" }
        }
        let unavailable = mode == .onlineAI && store.onlyLocal
        return Button {
            store.setMode(mode)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(mode.displayName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(unavailable ? Theme.textSecondary : Theme.textPrimary)
                    Spacer()
                    ZStack {
                        Circle().stroke(selected ? Theme.accent : Theme.border, lineWidth: 1.5).frame(width: 18, height: 18)
                        if selected { Circle().fill(Theme.accent).frame(width: 9, height: 9) }
                    }
                }
                Text(caption)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
                    .frame(minHeight: 30, alignment: .topLeading)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? Theme.mintSoft : Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(selected ? Theme.accent.opacity(0.75) : Theme.border, lineWidth: selected ? 1.5 : 1))
            .opacity(unavailable ? 0.78 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("models.mode.\(mode.rawValue)")
    }

    private var capabilitySection: some View {
        let caps = store.capabilities
        return VStack(alignment: .leading, spacing: 10) {
            Text("本机能力")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 28), GridItem(.flexible(), spacing: 28)], alignment: .leading, spacing: 0) {
                capabilityCell("课堂讲解与批改", caps?.chatDetail ?? "内置讲解、示范与规则批改", caps?.chatReady ?? true)
                capabilityCell("语音识别", caps?.asrDetail ?? "未安装本机语音识别组件", caps?.asrReady ?? false)
                capabilityCell("语音合成", caps?.ttsDetail ?? "检测系统声音中…", caps?.ttsReady ?? false)
                capabilityCell("精细发音评测", caps?.pronunciationDetail ?? "未安装", caps?.pronunciationEvalReady ?? false)
            }
        }
    }

    private func capabilityCell(_ title: String, _ detail: String, _ ready: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                HStack(spacing: 4) {
                    Text(ready ? "可用" : "未安装")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(ready ? Theme.greenText : Theme.textSecondary)
                    Image(systemName: ready ? "checkmark" : "info.circle")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(ready ? Theme.greenText : Theme.textTertiary)
                }
            }
            Text(detail)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(2)
                .frame(minHeight: 28, alignment: .topLeading)
            Rectangle().fill(Theme.border).frame(height: 1)
        }
        .padding(.vertical, 10)
    }

    private var advancedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button {
                withAnimation(.easeInOut(duration: 0.16)) { showAdvanced.toggle() }
            } label: {
                HStack {
                    Text("高级设置")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Image(systemName: showAdvanced ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showAdvanced {
                localModelSettings
                onlineSettings
            }
        }
    }

    private var localModelSettings: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("本机模型（Ollama 兼容 · 仅回环地址）")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Toggle(isOn: Binding(get: { store.ollamaEnabled }, set: { store.setOllamaEnabled($0) })) {
                Text("启用本机回环适配器").font(.system(size: 14)).foregroundStyle(Theme.textPrimary)
            }
            .toggleStyle(.switch)
            .tint(Theme.accent)
            Text("严格「仅本机」默认不启用外部进程。启用后只连接 127.0.0.1 / localhost 上你已有的 Ollama，不会连接其他地址；外部进程的后台行为不在应用保证范围内。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                TextField("http://127.0.0.1:11434", text: $store.ollamaEndpoint)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border))
                    .frame(width: 250)
                Button("保存地址") { store.saveOllamaEndpoint() }
                    .buttonStyle(SecondaryButtonStyle())
                Button(store.isProbing ? "检测中…" : "重新检测本机模型") {
                    Task { await store.probeLocalModel() }
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(store.isProbing || !store.ollamaEnabled)
                Spacer()
            }
            Text("检测结果：\(store.probeDetail)")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            if !store.localModels.isEmpty {
                HStack(spacing: 10) {
                    Text("选择模型").font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    Picker("", selection: Binding(get: { store.selectedLocalModel.isEmpty ? (store.localModels.first ?? "") : store.selectedLocalModel }, set: { store.selectLocalModel($0) })) {
                        ForEach(store.localModels, id: \.self) { name in
                            Text(name).tag(name)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 230)
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 18, radius: 16, fill: Theme.cardMuted)
    }

    private var onlineSettings: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("在线服务（OpenAI 兼容 · 需关闭仅本机并逐项授权）")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 10) {
                formField("服务地址（https://…/v1）", text: $store.onlineBaseURL)
                formField("模型名称", text: $store.onlineModel)
            }
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "key").font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                    SecureField(store.onlineKeyPresent ? "API 密钥已保存在系统钥匙串（不显示）" : "输入 API 密钥", text: $store.onlineAPIKeyInput)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border))
                if store.onlineKeyPresent {
                    Button("删除密钥") { store.deleteOnlineKey() }
                        .buttonStyle(LinkButtonStyle(color: Theme.danger))
                }
            }
            HStack(spacing: 10) {
                formField("输入价格 / 1K tokens", text: $store.priceInput)
                formField("输出价格 / 1K tokens", text: $store.priceOutput)
                formField("每日额度", text: $store.budgetDaily)
                formField("每月额度", text: $store.budgetMonthly)
            }
            Text("无法估算费用（未配置价格或额度为 0）时不会自动调用付费服务。费用为按配置估算，不等于服务商实际账单。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
            HStack(spacing: 18) {
                permissionToggle("文本发送授权", key: "ai.text", value: store.permText)
                permissionToggle("音频授权", key: "ai.audio", value: store.permAudio)
                permissionToggle("个人材料授权", key: "ai.material", value: store.permMaterial)
                Spacer()
            }
            Text("首期在线任务只发送本题必要文本；音频与个人材料授权仅登记，不发送。撤权会递增许可代次并立即作废在途结果。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
            HStack(spacing: 10) {
                Button("保存在线设置") { store.saveOnlineSettings() }
                    .buttonStyle(PrimaryButtonStyle())
                Button("刷新额度") { store.loadModelsState() }
                    .buttonStyle(SecondaryButtonStyle())
                Spacer()
            }
            if let budget = store.budget {
                budgetPanel(budget)
            }
            if !store.usageRows.isEmpty {
                usageList
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 18, radius: 16, fill: Theme.cardMuted)
    }

    private func formField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border))
    }

    private func permissionToggle(_ title: String, key: String, value: Bool) -> some View {
        Toggle(isOn: Binding(get: { value }, set: { store.setPermission(key, $0) })) {
            Text(title).font(.system(size: 13)).foregroundStyle(Theme.textPrimary)
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .tint(Theme.accent)
    }

    private func budgetPanel(_ budget: BudgetStatus) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("额度与用量（本机估算）")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 22) {
                budgetItem("今日上限", formatCost(budget.dailyLimit))
                budgetItem("今日已用", formatCost(budget.spentToday))
                budgetItem("在途预留", formatCost(budget.reservedToday))
                budgetItem("本月已用", formatCost(budget.spentMonth))
                budgetItem("本月上限", formatCost(budget.monthlyLimit))
                budgetItem("剩余可用", formatCost(budget.remaining))
            }
            if budget.warning80 {
                Text("今日额度已达到 80% 以上，请留意用量。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.amberText)
            }
            if budget.remaining <= 0 && (budget.dailyLimit > 0 || budget.monthlyLimit > 0) {
                Text("额度不足：新的付费请求会被暂停，可继续本机练习，已保存的回答不受影响。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.amberText)
            }
        }
        .softCard(padding: 12, radius: 12, fill: Theme.card)
    }

    private func budgetItem(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
            Text(value).font(.system(size: 14, weight: .semibold)).monospacedDigit().foregroundStyle(Theme.textPrimary)
        }
    }

    private var usageList: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("最近请求")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            ForEach(store.usageRows.prefix(5)) { row in
                HStack(spacing: 10) {
                    Text(row.task).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textPrimary)
                    Text(row.day).font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
                    Spacer()
                    Text(usageStatusLabel(row.status))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(row.status == "settled" ? Theme.greenText : Theme.amberText)
                    Text("≈ " + formatCost(row.estimatedCost))
                        .font(.system(size: 11)).monospacedDigit().foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .softCard(padding: 12, radius: 12, fill: Theme.card)
    }

    private func usageStatusLabel(_ status: String) -> String {
        switch status {
        case "settled": return "已结算"
        case "reserved": return "在途预留"
        case "pending_verification": return "待核实"
        case "released": return "已释放"
        default: return status
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button {
                store.selectSidebar(.classroom)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "waveform").font(.system(size: 13, weight: .bold))
                    Text("回到 AI 课堂")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            Spacer()
            Button {
                store.navigate(to: .backup)
            } label: {
                HStack(spacing: 3) {
                    Text("管理学习备份")
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(LinkButtonStyle())
        }
        .padding(.top, 4)
    }
}

// MARK: - Backup & Restore

struct BackupRestoreView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if let preview = store.backupPreview {
                previewScreen(preview)
            } else {
                manageScreen
            }
        }
        .fileImporter(isPresented: $store.showBackupImporter, allowedContentTypes: [englishBackupContentType, .data], allowsMultipleSelection: false) { result in
            switch result {
            case .success(let urls):
                if let url = urls.first { store.selectBackupFile(url) }
            case .failure(let error):
                store.alertMessage = "无法选择备份文件：\(error.localizedDescription)"
            }
        }
        .alert("清空所有个人学习记录？", isPresented: Binding(
            get: { store.clearConfirmStage == 1 },
            set: { newValue in if !newValue && store.clearConfirmStage == 1 { store.clearConfirmStage = 0 } }
        )) {
            Button("取消", role: .cancel) { store.clearConfirmStage = 0 }
            Button("继续", role: .destructive) {
                DispatchQueue.main.async { store.clearConfirmStage = 2 }
            }
        } message: {
            Text("将清除应用内个人学习库、收藏、笔记、保存的录音、诊断缓存与可回退副本；内置课包保留。不会删除你已导出到外部的文件。")
        }
        .alert("再次确认：清空后无法恢复", isPresented: Binding(
            get: { store.clearConfirmStage == 2 },
            set: { newValue in if !newValue && store.clearConfirmStage == 2 { store.clearConfirmStage = 0 } }
        )) {
            Button("取消", role: .cancel) { store.clearConfirmStage = 0 }
            Button("确认清空个人数据", role: .destructive) {
                store.clearConfirmStage = 0
                store.clearPersonalDataAndReset()
            }
        } message: {
            Text("这一步会永久删除本机个人学习记录，只保留内置课包。")
        }
    }

    private var manageScreen: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                PageHeader(title: "备份与恢复", subtitle: "个人学习库独立于课包，可单独备份、恢复与清除。学习备份不包含模型凭据、授权与临时录音。")
                exportCard
                if let summary = store.lastBackupSummary {
                    lastBackupCard(summary)
                }
                if let message = store.backupMessage {
                    statusBanner(message)
                }
                restoreCard
                if !store.backupHistory.isEmpty {
                    historySection
                }
                clearCard
            }
        }
    }

    private var exportCard: some View {
        HStack(spacing: 14) {
            IconTile(symbol: "externaldrive", size: 46)
            VStack(alignment: .leading, spacing: 4) {
                Text("我的英语学习备份")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("个人库一致快照 / 进度、证据、复习、收藏与笔记 / 不包含模型凭据")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button {
                store.exportBackup()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "square.and.arrow.up").font(.system(size: 12, weight: .semibold))
                    Text("导出学习备份")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("backup.export")
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func lastBackupCard(_ summary: BackupSummary) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.greenText)
            VStack(alignment: .leading, spacing: 2) {
                Text("最近导出：\(summary.fileName)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text("学习记录 \(summary.manifest.records) 条 · 收藏与笔记 \(summary.manifest.favoritesAndNotes) 条 · 到期复习 \(summary.manifest.dueReviews) 项 · \(formatBytes(summary.sizeBytes)) · \(formatDate(summary.manifest.createdAt))")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button("在访达中显示") { store.revealBackupInFinder(summary) }
                .buttonStyle(SecondaryButtonStyle())
        }
        .softCard(padding: 14, radius: 14, fill: Theme.greenSoft)
    }

    private func statusBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "info.circle").foregroundStyle(Theme.accent)
            Text(message).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textPrimary)
            Spacer()
            if store.restoreResult != nil {
                Button("知道了") { store.restoreResult = nil }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
        }
        .softCard(padding: 13, radius: 12, fill: Theme.mintSoft)
    }

    private var restoreCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                IconTile(symbol: "arrow.uturn.backward.circle", size: 46)
                VStack(alignment: .leading, spacing: 4) {
                    Text("从备份恢复")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("恢复前只读预检：验证格式、来源、完整性、结构版本与容量，确认前不改变当前档案。确认覆盖前会自动为当前档案留一份可回退副本。")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Button("选择备份文件…") { store.showBackupImporter = true }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("backup.choose")
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("备份记录")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            VStack(spacing: 6) {
                ForEach(store.backupHistory.prefix(6)) { item in
                    HStack(spacing: 10) {
                        Image(systemName: item.kind == "restore" ? "arrow.uturn.backward" : (item.kind == "rollback" ? "clock.arrow.circlepath" : "externaldrive"))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 20)
                        Text(item.fileName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Text(item.day).font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private var clearCard: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("清空个人数据")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.danger)
                Text("二次确认后清除应用内个人库、索引、保存的录音与回退副本，保留内置课包。不会同步删除已导出的外部文件。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button("清空个人数据") { store.clearConfirmStage = 1 }
                .buttonStyle(SecondaryButtonStyle())
                .foregroundStyle(Theme.danger)
        }
        .padding(18)
        .background(Theme.dangerBg.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.danger.opacity(0.25), lineWidth: 1))
    }

    // MARK: Preview screen (设计 09)

    private func previewScreen(_ preview: BackupPreview) -> some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                PageHeader(title: "恢复前，先确认这份备份", subtitle: "正在预览本机文件。当前的学习档案还没有被修改。")
                previewSummaryCard(preview)
                if let manifest = preview.manifest, preview.valid {
                    Text("将恢复的个人记录")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.textPrimary)
                    HStack(alignment: .top, spacing: 0) {
                        previewStat(value: "\(manifest.records) 条", label: "学习记录", detail: "包含首次尝试和提示")
                        previewStat(value: "\(manifest.favoritesAndNotes) 条", label: "收藏与笔记", detail: "保留原义项和来源")
                        previewStat(value: "\(manifest.dueReviews) 项", label: "到期复习", detail: "沿用原复习日期")
                    }
                    relinkBanner(preview)
                    if store.backupPreviewExpanded {
                        previewDetails(preview, manifest: manifest)
                    }
                    previewButtons(preview)
                } else {
                    invalidPreview(preview)
                }
            }
        }
    }

    private func previewSummaryCard(_ preview: BackupPreview) -> some View {
        HStack(spacing: 14) {
            IconTile(symbol: "externaldrive", size: 46, tint: preview.valid ? Theme.accent : Theme.danger, fill: preview.valid ? Theme.mintSoft : Theme.dangerBg)
            VStack(alignment: .leading, spacing: 4) {
                Text("我的英语学习备份")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("本地备份 / \(preview.valid ? "完整性检查通过" : "预检未通过") / 不包含模型凭据")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                if let manifest = preview.manifest {
                    Text("导出时间 \(formatDate(manifest.createdAt)) · 文件 \(formatBytes(preview.fileSizeBytes)) · 结构版本 \(manifest.schemaVersion)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer()
            StatusBadge(text: preview.valid ? "可恢复" : "无法恢复", foreground: preview.valid ? Theme.greenText : Theme.danger, background: preview.valid ? Theme.greenSoft : Theme.dangerBg)
                .accessibilityIdentifier("backup.preview.badge")
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func previewStat(value: String, label: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityIdentifier("backup.preview.stat.\(label)")
            Text(detail)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func relinkBanner(_ preview: BackupPreview) -> some View {
        Group {
            if !preview.missingPacks.isEmpty {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "exclamationmark.circle").font(.system(size: 18, weight: .semibold)).foregroundStyle(Theme.amberText).padding(.top, 1)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("有 \(preview.missingPacks.count) 个课包需要重新关联")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Theme.amberText)
                        Text("可以先恢复记录，再从本机导入课程。确认覆盖前将为当前档案留一份可回退的副本；缺教材的内容保留笔记、复习日期和历史证据，不记成错题。")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(padding: 16, radius: 14, fill: Theme.amberBg)
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.greenText)
                    Text(preview.relinkablePackCount > 0 ? "所需课包均已安装（有 \(preview.relinkablePackCount) 个版本不同，将按稳定编号重新关联）。" : "所需课包均已安装，可以直接恢复。")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                }
                .softCard(padding: 14, radius: 14, fill: Theme.greenSoft)
            }
        }
    }

    private func previewDetails(_ preview: BackupPreview, manifest: BackupManifest) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("核对范围")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("备份包含的课包：\(manifest.packs.map { "\($0.packId) \($0.packVersion)" }.joined(separator: "、"))")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            if !preview.missingPacks.isEmpty {
                Text("本机缺少：\(preview.missingPacks.map { "\($0.packId) \($0.packVersion)" }.joined(separator: "、"))，恢复后先显示待关联，可从磁盘导入补齐。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
            Text("恢复时：保存当前档案的回退副本，在同一事务中恢复个人数据。备份内的草稿和断点会保留；外部服务关闭、相关授权重置，课包按本机已安装资源关联。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 14, radius: 14, fill: Theme.cardMuted)
    }

    private func invalidPreview(_ preview: BackupPreview) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "xmark.octagon").font(.system(size: 18, weight: .semibold)).foregroundStyle(Theme.danger).padding(.top, 1)
                VStack(alignment: .leading, spacing: 4) {
                    Text("这份备份无法恢复")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.danger)
                    ForEach(preview.issues, id: \.self) { issue in
                        Text("· \(issue)").font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                    Text("当前的学习档案没有被修改。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Button("取消") { store.cancelBackupPreview() }
                .buttonStyle(SecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.dangerBg)
    }

    private func previewButtons(_ preview: BackupPreview) -> some View {
        HStack(spacing: 12) {
            if !preview.missingPacks.isEmpty {
                Button {
                    store.navigate(to: .resources)
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "shippingbox").font(.system(size: 13, weight: .semibold))
                        Text("检查所需课包")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                Button(store.isRestoring ? "正在恢复…" : "仍然恢复记录") { store.confirmRestore() }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(store.isRestoring)
            } else {
                Button {
                    store.confirmRestore()
                } label: {
                    Text(store.isRestoring ? "正在恢复…" : "确认恢复")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(store.isRestoring)
                .accessibilityIdentifier("backup.preview.confirm")
            }
            Button("取消") { store.cancelBackupPreview() }
                .buttonStyle(SecondaryButtonStyle())
            Spacer()
            Button(store.backupPreviewExpanded ? "收起核对范围" : "继续核对范围") {
                withAnimation(.easeInOut(duration: 0.16)) { store.backupPreviewExpanded.toggle() }
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .padding(.top, 4)
    }
}

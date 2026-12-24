import SwiftUI
import AppKit

struct RootView: View {
    @EnvironmentObject var store: AppStore
    @FocusState private var quickFocused: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { geometry in
                let sidebarW: CGFloat = store.v2Focus ? 0 : (store.navMode == .v2 && geometry.size.width < 1160 ? 175 : 215)
                let contentW = max(320, geometry.size.width - sidebarW)
                HStack(spacing: 0) {
                    if !store.v2Focus { SidebarView(width: sidebarW) }
                    VStack(spacing: 0) {
                        TopBarView(quickFocused: $quickFocused)
                        if store.navMode == .classic { Rectangle().fill(Theme.border).frame(height: 1) }
                        pageContent
                            .frame(minWidth: 0, maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .background(Theme.contentBackground)
                    }
                    .frame(width: contentW, alignment: .topLeading)
                }
                .frame(width: geometry.size.width, alignment: .leading)
            }
            .ignoresSafeArea(.container, edges: .top)

            if let toast = store.toastMessage {
                ToastView(message: toast)
                    .padding(.bottom, 28)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .background(Theme.pageBackground)
        .onAppear { applyAppAppearance(store.appearance) }
        .onChange(of: store.appearance) { _, newValue in applyAppAppearance(newValue) }
        .animation(.easeInOut(duration: 0.2), value: store.toastMessage)
        .animation(.easeInOut(duration: 0.18), value: store.currentPage)
        .onChange(of: store.quickFocusTick) { _, _ in
            quickFocused = true
        }
        .sheet(item: $store.v2NoteEditor) { target in
            V2NoteEditorSheet(target: target, initialBody: store.noteBody(kind: target.kind, refID: target.refID))
                .environmentObject(store)
        }
        .sheet(isPresented: $store.v2ShowBudget) { V2BudgetSheet().environmentObject(store) }
        .sheet(isPresented: $store.v2ShowQuick) { V2QuickSheet().environmentObject(store) }
        .sheet(isPresented: $store.showCustomMinutesSheet) {
            CustomMinutesSheet().environmentObject(store)
        }
        .sheet(isPresented: $store.showStageSwitchPreview) {
            StageSwitchPreviewSheet().environmentObject(store)
        }
        .sheet(isPresented: $store.showStageSwitchBackConfirm) {
            StageSwitchBackConfirmSheet().environmentObject(store)
        }
        .alert("提示", isPresented: Binding(get: { store.alertMessage != nil }, set: { if !$0 { store.alertMessage = nil } })) {
            Button("知道了", role: .cancel) { store.alertMessage = nil }
        } message: {
            Text(store.alertMessage ?? "")
        }
    }

    // 统一由 AppKit 外观驱动：preferredColorScheme(nil) 不会清掉此前写入的环境与窗口覆盖，
    // 移除该修饰符后 SwiftUI colorScheme 随窗口 effectiveAppearance 走，system 置 nil 即跟随系统
    private func applyAppAppearance(_ value: String) {
        let appearance: NSAppearance?
        switch value {
        case "dark": appearance = NSAppearance(named: .darkAqua)
        case "light": appearance = NSAppearance(named: .aqua)
        default: appearance = nil
        }
        NSApp.appearance = appearance
        for window in NSApp.windows { window.appearance = appearance }
        DispatchQueue.main.async {
            NSApp.appearance = appearance
            for window in NSApp.windows { window.appearance = appearance }
        }
    }

    @ViewBuilder
    private var pageContent: some View {
        switch store.currentPage {
        case .guided(let page):
            GuidedView(page: page).id(page)
        case .today:
            TodayView()
        case .wordbook:
            VocabularyRootView()
        case .customWordbook:
            WordBookView()
        case .listening:
            ListeningView()
        case .classroom:
            ClassroomView()
        case .dictionary:
            if store.navMode == .v2 { V2DictionaryView() } else { DictionaryView() }
        case .writing:
            WritingView()
        case .reading:
            ReadingView()
        case .report:
            ReportView()
        case .resources:
            ResourceCenterView()
        case .models:
            ModelsPermissionsView()
        case .backup:
            BackupRestoreView()
        case .courses:
            CoursesView()
        case .courseDetail(let id):
            CourseDetailView(courseId: id)
        case .review:
            ReviewView()
        case .v2Today:
            V2TodayView()
        case .v2Courses:
            V2CoursesView()
        case .v2Unit(let id):
            V2UnitView(unitID: id)
        case .v2Specialty:
            V2SpecialtyView()
        case .v2Scenes:
            V2ScenesView()
        case .v2Scene(let id):
            V2SceneView(sceneID: id)
        case .v2Teacher:
            V2TeacherView()
        case .v2Center:
            V2CenterView()
        case .v2Settings:
            V2SettingsView()
        case .v2Step(let id):
            V2StepView(stepID: id)
        case .v2Practice(let key):
            V2StepView(stepID: key)
        case .v2Placement:
            V2StepView(stepID: "placement")
        case .v2Summary:
            V2SummaryView()
        case .stageLearning:
            StageOverviewView()
        case .stageGate(let id):
            StageGateDetailView(gateID: id)
        case .stageSection(let id):
            StageSectionView(sectionID: id)
        case .stageCheck(let id):
            StageCheckView(sessionID: id)
        case .stageQuick:
            StageQuickView()
        }
    }
}

struct ToastView: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Color(hex: 0x1B2A26).opacity(0.94))
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.18), radius: 12, y: 4)
    }
}

struct CustomMinutesSheet: View {
    @EnvironmentObject var store: AppStore
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("自定义本次时长")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("5–180 分钟。只影响本次推荐与时长预算，不会累计成欠课。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
            HStack(spacing: 10) {
                TextField("例如 8", text: $store.customMinutesText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 17, weight: .semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(store.customMinutesError == nil ? Theme.border : Theme.danger.opacity(0.6)))
                    .focused($fieldFocused)
                    .onSubmit { store.applyCustomMinutes() }
                Text("分钟").font(Theme.bodyFont).foregroundStyle(Theme.textSecondary)
            }
            if let error = store.customMinutesError {
                Text(error)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.danger)
                    .accessibilityIdentifier("customMinutes.error")
            }
            HStack {
                Spacer()
                Button("取消") { store.showCustomMinutesSheet = false }
                    .buttonStyle(SecondaryButtonStyle())
                Button("开始") { store.applyCustomMinutes() }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(26)
        .frame(width: 360)
        .background(Theme.card)
        .onAppear {
            store.customMinutesError = nil
            fieldFocused = true
        }
    }
}

// MARK: - Sidebar

struct SidebarView: View {
    @EnvironmentObject var store: AppStore
    var width: CGFloat = 215

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            brand.padding(.top, 54).padding(.horizontal, 20).padding(.bottom, 20)
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 3) {
                    if store.navMode == .v2 {
                        sectionLabel("学 习")
                        ForEach(V2Section.visible) { item in
                            if item == .library { Divider().padding(.vertical, 13).padding(.horizontal, 10) }
                            v2SidebarButton(item)
                        }
                    } else {
                        sectionLabel("学习")
                        sidebarButton(.today)
                        sidebarButton(.wordbook)
                        sectionLabel("练习").padding(.top, 14)
                        ForEach([SidebarItem.listening, .classroom, .dictionary, .writing]) { sidebarButton($0) }
                        sectionLabel("我的").padding(.top, 14)
                        ForEach([SidebarItem.report, .resources, .models, .backup]) { sidebarButton($0) }
                        Button("返回 2.0") { store.setNavMode(.v2) }.buttonStyle(LinkButtonStyle()).padding(12)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            Spacer(minLength: 6)
            if store.navMode == .v2 {
                v2SidebarButton(.settings).padding(.horizontal, 12)
            }
            footer
        }
        .frame(width: width)
        .background(Theme.sidebarBackground)
        .overlay(Rectangle().fill(Theme.border).frame(width: 1), alignment: .trailing)
    }

    private var brand: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Theme.hero)
                if store.navMode == .v2 {
                    Image(systemName: "book.fill").font(.system(size: 18, weight: .semibold)).foregroundStyle(Color(hex: 0xE7F7EA))
                    Circle().fill(Color(hex: 0xFFD487)).frame(width: 6, height: 6).offset(x: 9, y: -8)
                } else {
                    Image(systemName: "waveform").font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.heroMint)
                }
            }
            .frame(width: 38, height: 38)
            Text("EnglishOS")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(Theme.textTertiary)
            .padding(.horizontal, 12)
            .padding(.bottom, 4)
    }

    private func sidebarButton(_ item: SidebarItem) -> some View {
        let selected = store.isClassicPage && store.sidebarSelection == item
        return Button {
            store.selectSidebar(item)
        } label: {
            HStack(spacing: 11) {
                Image(systemName: item.symbol)
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 20)
                Text(item.title)
                    .font(.system(size: 15, weight: selected ? .semibold : .regular))
                Spacer(minLength: 0)
            }
            .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(selected ? Theme.selection : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sidebar.\(item.rawValue)")
    }

    private func v2SidebarButton(_ item: V2Section) -> some View {
        let selected = store.navMode == .v2 && store.v2SectionSelection == item
        return Button {
            store.selectV2Section(item)
        } label: {
            HStack(spacing: 11) {
                Image(systemName: item.symbol)
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 20)
                Text(item.title)
                    .font(.system(size: 15, weight: selected ? .semibold : .regular))
                Spacer(minLength: 0)
                if selected { Circle().fill(Theme.accent).frame(width: 6, height: 6) }
            }
            .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(selected ? Theme.selection : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sidebar.v2.\(item.rawValue)")
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Theme.border).frame(height: 1).padding(.horizontal, 16)
            Button {
                store.goToRoot(.models)
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "lock")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    Text("仅本机")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    if !store.onlyLocal {
                        Text("已关闭")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.amberText)
                    }
                    Spacer()
                    Circle()
                        .fill(store.onlyLocal ? Theme.accent : Theme.textFaint)
                        .frame(width: 9, height: 9)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(store.onlyLocal ? "「仅本机」已开启：停止一切外部请求。点击管理权限" : "「仅本机」已关闭：仍会按授权逐项检查。点击管理权限")
        }
    }
}

// MARK: - Top bar

struct TopBarView: View {
    @EnvironmentObject var store: AppStore
    var quickFocused: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: 8) {
            if store.navMode == .classic || store.pages.count > 1 || !store.forwardStack.isEmpty {
            Button { store.goBack() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(store.pages.count > 1 ? Theme.textSecondary : Theme.textFaint)
            .disabled(store.pages.count <= 1)
            .accessibilityLabel("后退")

            Button { store.goForward() } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(store.forwardStack.isEmpty ? Theme.textFaint : Theme.textSecondary)
            .disabled(store.forwardStack.isEmpty)
            .accessibilityLabel("前进")
            }

            if store.navMode == .v2 {
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.breadcrumb().last ?? "今日学习").font(Theme.titleFont).foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text(store.currentPage == .guided(.home) ? Date().formatted(.dateTime.month(.wide).day().weekday(.wide)) + " · 本地学习" : "EnglishOS / " + store.v2SectionSelection.title)
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                }
                .padding(.leading, 8)
            } else { breadcrumb.padding(.leading, 8) }
            Spacer(minLength: 16)
            if !store.v2Focus {
                quickLookupField
                if store.navMode == .v2 {
                    Button { store.v2ShowQuick = true } label: { Image(systemName: "bolt").font(.system(size: 19)).padding(10) }
                        .buttonStyle(.plain).foregroundStyle(Theme.accent).accessibilityLabel("快速练习")
                }
            }
        }
        .padding(.horizontal, 32)
        .frame(height: store.navMode == .v2 ? 106 : 54)
        .background(Theme.contentBackground.overlay(WindowDragView()))
    }

    private var breadcrumb: some View {
        let parts = store.breadcrumb()
        return HStack(spacing: 8) {
            ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                if index > 0 {
                    Text("/").font(.system(size: 13)).foregroundStyle(Theme.textFaint)
                }
                Text(part)
                    .font(.system(size: 14, weight: index == parts.count - 1 ? .semibold : .regular))
                    .foregroundStyle(index == parts.count - 1 ? Theme.textPrimary : Theme.textSecondary)
            }
        }
        .lineLimit(1)
    }

    private var quickLookupField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            TextField(store.navMode == .v2 ? "搜索离线词库" : "查本机词典", text: $store.quickQuery)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .focused(quickFocused)
                .onSubmit {
                    store.openDictionaryFromTopBar()
                    quickFocused.wrappedValue = false
                }
            Text("⌘K")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.horizontal, 12)
        .frame(width: 236, height: 34)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(quickFocused.wrappedValue ? Theme.accent.opacity(0.6) : Theme.border, lineWidth: 1))
        .accessibilityIdentifier("topbar.quickLookup")
    }
}

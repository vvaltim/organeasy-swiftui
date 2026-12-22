import SwiftData
import SwiftUI

struct MainTabView: View {
    private enum AppTab: String, Hashable {
        case home
        case assistant
        case investments
    }

    private enum FirstLaunch {
        static let key = "didOpenAppTabs"

        static func initialTab() -> AppTab {
            let isFirst = !UserDefaults.standard.bool(forKey: key)
            UserDefaults.standard.set(true, forKey: key)
            let hasLegacyData = FileManager.default.fileExists(
                atPath: LegacyDataImporter.defaultStoreURL.path(percentEncoded: false)
            )
            return isFirst && !hasLegacyData && !ShowcaseMode.isEnabled ? .investments : .home
        }
    }

    @Environment(\.modelContext) private var modelContext
    @Query private var entries: [MonthlyEntry]
    @State private var selectedTab = FirstLaunch.initialTab()
    @State private var isPresentingNewEntry = false
    @State private var isPresentingSuggestion = false
    @State private var isShowingFeedbackPrompt = false
    @ObservedObject private var ads = AdsCoordinator.shared
    @Environment(\.scenePhase) private var scenePhase

    private var indexSignature: Int {
        var hasher = Hasher()
        for entry in entries {
            hasher.combine(entry.id)
            hasher.combine(entry.name)
            hasher.combine(entry.amount)
            hasher.combine(entry.dueDate)
            hasher.combine(entry.paymentDate)
            hasher.combine(entry.type)
            hasher.combine(entry.referenceMonth)
        }
        hasher.combine(Calendar.current.startOfDay(for: .now))
        return hasher.finalize()
    }

    var body: some View {
        tabs
            .task {
                InvestmentFirebase.start()
                AdsConfig.fetch()
                await PurchaseStore.shared.load()
                await AdsCoordinator.shared.prepare()
                LegacyDataImporter.runIfNeeded(into: modelContext)
            }
            .task {
                await offerFeedbackPromptIfNeeded()
            }
            .task(id: indexSignature) {
                WidgetSync.update(with: entries)
                await BillStore.reindex(entries)
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { WidgetSync.update(with: entries) }
                Task { await AdsCoordinator.shared.scenePhaseChanged(active: phase == .active) }
            }
            .onChange(of: selectedTab) { _, tab in
                AppAnalytics.click("tab_\(tab.rawValue)", tab.rawValue)
            }
            .onOpenURL { url in
                guard url.scheme == "organeasy" else { return }
                selectedTab = .home
                if url.host() == "nova" {
                    isPresentingNewEntry = true
                    AppAnalytics.log("widget_open", ["action": "new_entry"])
                } else {
                    AppAnalytics.log("widget_open", ["action": url.host() ?? "home"])
                }
            }
            .sheet(isPresented: $isPresentingNewEntry) {
                MonthlyEntryFormView(entryToEdit: nil)
            }
            .sheet(isPresented: $isPresentingSuggestion) {
                SuggestionSheetView()
            }
            .sheet(isPresented: Binding(get: { ads.isAskingConsent }, set: { _ in })) {
                AdConsentView { ads.consentContinue() }
            }
            .alert("Ajude a melhorar o app!", isPresented: $isShowingFeedbackPrompt) {
                Button("Enviar sugestão") {
                    AppAnalytics.click("prompt_suggest", "home")
                    isPresentingSuggestion = true
                }
                if !FeedbackPrompt.jaAvaliou {
                    Button("Avaliar o app") {
                        AppAnalytics.click("prompt_rate", "home")
                        SuggestionService.rateApp()
                    }
                }
                Button("Agora não", role: .cancel) { AppAnalytics.click("prompt_later", "home") }
            } message: {
                Text("Tem alguma sugestão para deixar o OrganEasy melhor?")
            }
        #if DEBUG
            .showcaseContainer()
        #endif
    }

    /// Popup periódico de sugestão: só na Home, sem folha aberta, sem anúncio e sem pedido nativo de avaliação na sessão.
    private func offerFeedbackPromptIfNeeded() async {
        guard !ShowcaseMode.isEnabled else { return }
        FeedbackPrompt.registrarAbertura()
        for delay in [4, 15, 45] as [Double] {
            try? await Task.sleep(for: .seconds(delay))
            guard FeedbackPrompt.deveMostrar(), !AdConsent.shownThisSession else { return }
            if scenePhase == .active, selectedTab == .home, !isPresentingNewEntry,
               !isPresentingSuggestion, !SuggestionService.isCoveredByAnotherScreen {
                FeedbackPrompt.marcarMostrado()
                isShowingFeedbackPrompt = true
                AppAnalytics.log("suggestion_prompt_shown")
                return
            }
        }
    }

    private var tabs: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: Icon.listBulletRectanglePortrait.rawValue, value: AppTab.home) {
                MonthlyEntryListView()
            }

            Tab("Minha IA", systemImage: SummaryIcon.brain.rawValue, value: AppTab.assistant) {
                SummaryView()
            }

            Tab("Investimentos", systemImage: "chart.line.uptrend.xyaxis", value: AppTab.investments) {
                InvestmentsView()
            }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(OrganEasyModelContainer.preview)
}

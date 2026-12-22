import SwiftUI
import SwiftData
#if !DEBUG
import Clarity
#endif

@main
struct OrganEasyAppiOS: App {
    @Environment(\.scenePhase) private var scenePhase

    init() {
        ErrorTracking.start()
        ClarityMedicao.iniciar()
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .mascaraClarity()
        }
        .modelContainer(OrganEasyModelContainer.shared)
        .onChange(of: scenePhase) { _, fase in
            if fase == .active { ClarityMedicao.mascararJanelas() }
        }
    }
}

/// Microsoft Clarity (gravação de sessão e mapa de calor) só em Release.
/// App de finanças: TUDO é mascarado (valores, contas, saldos, nomes, campos digitados);
/// o Clarity registra só toques, rolagem e a estrutura das telas, nunca o conteúdo.
enum ClarityMedicao {
    static func iniciar() {
        #if !DEBUG
        _ = ClaritySDK.initialize(config: ClarityConfig(projectId: "zmwgjta0qe"))
        #endif
    }

    /// Máscara em todas as janelas do app (cobre folhas modais, alertas e teclado).
    static func mascararJanelas() {
        #if !DEBUG
        for cena in UIApplication.shared.connectedScenes {
            guard let janelaCena = cena as? UIWindowScene else { continue }
            for janela in janelaCena.windows { ClaritySDK.maskView(janela) }
        }
        #endif
    }
}

extension View {
    /// Máscara do Clarity em toda a árvore SwiftUI (no-op em Debug).
    @ViewBuilder func mascaraClarity() -> some View {
        #if DEBUG
        self
        #else
        self.clarityMask()
        #endif
    }
}

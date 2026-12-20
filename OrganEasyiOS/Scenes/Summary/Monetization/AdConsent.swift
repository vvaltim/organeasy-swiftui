import AppTrackingTransparency
import Foundation

/// Consentimento de anúncios (diretriz de publicação, seção 3). Módulo autocontido em UserDefaults:
/// - já na 1ª abertura após instalar, antes de qualquer anúncio, se o pedido de rastreamento da Apple (ATT)
///   ainda não foi respondido e o popup nunca apareceu: o app mostra a própria explicação (AdConsentView) e,
///   no "Continuar", abre o ATT (regra de 20/12/2026: o revisor abre o app uma vez só);
/// - anúncio personalizado só com ATT "autorizado"; nos outros casos, não personalizado (npa=1).
/// Sem formulário do Google (UMP): na Europa, Reino Unido e Suíça o app não mostra anúncios.
enum AdConsent {
    static let minimumOpens = 1

    // MARK: - Dependências (trocáveis nos testes)

    nonisolated(unsafe) static var defaults = UserDefaults.standard
    nonisolated(unsafe) static var trackingStatus: () -> ATTrackingManager.AuthorizationStatus = {
        ATTrackingManager.trackingAuthorizationStatus
    }
    nonisolated(unsafe) static var requestTracking: () async -> Void = {
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }

    private enum Key {
        static let opens = "adConsent.opens"
        static let popupShown = "adConsent.popupShown"
    }

    // MARK: - Estado da sessão

    nonisolated(unsafe) private(set) static var shownThisSession = false
    nonisolated(unsafe) private static var openRegistered = false

    // MARK: - API

    static var opens: Int { defaults.integer(forKey: Key.opens) }

    /// Conta a abertura uma vez por processo.
    static func registerOpen() {
        guard !openRegistered else { return }
        openRegistered = true
        defaults.set(opens + 1, forKey: Key.opens)
    }

    static func shouldShowPopup() -> Bool {
        opens >= minimumOpens && !defaults.bool(forKey: Key.popupShown) && trackingStatus() == .notDetermined
    }

    /// Grava "popup mostrado" ANTES de mostrar: se o app fechar no meio, ele não volta.
    static func markShown() {
        defaults.set(true, forKey: Key.popupShown)
        shownThisSession = true
    }

    /// Lido a cada pedido de anúncio (a pessoa pode mudar nos Ajustes).
    static var nonPersonalized: Bool { trackingStatus() != .authorized }

    static func resetSessionForTests() {
        shownThisSession = false
        openRegistered = false
    }
}

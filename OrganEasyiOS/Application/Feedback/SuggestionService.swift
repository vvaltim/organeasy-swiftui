import Foundation
import StoreKit
import UIKit

/// Envio de sugestões para o Firestore (REST, sem login) e atalho para avaliar o app.
enum SuggestionService {
    static let maxLength = 1000
    static let minLength = 3
    static let maxPerDay = 5
    static let appStoreID = "6748037720"

    private enum Key {
        static let day = "suggestion.sendDay"
        static let count = "suggestion.sendCount"
    }

    enum Failure: Error {
        case dailyLimit
        case network
    }

    // MARK: - Limite diário

    private static var todayKey: String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: FeedbackPrompt.agora())
    }

    static var sendsToday: Int {
        let d = FeedbackPrompt.defaults
        return d.string(forKey: Key.day) == todayKey ? d.integer(forKey: Key.count) : 0
    }

    static var hasReachedDailyLimit: Bool { sendsToday >= maxPerDay }

    private static func registerSend() {
        let d = FeedbackPrompt.defaults
        let count = sendsToday + 1
        d.set(todayKey, forKey: Key.day)
        d.set(count, forKey: Key.count)
    }

    // MARK: - Envio

    private static var projectID: String { plistValue("PROJECT_ID") ?? "invest-fc7e9" }
    private static var apiKey: String? { plistValue("API_KEY") }

    private static func plistValue(_ key: String) -> String? {
        guard let url = Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"),
              let dict = NSDictionary(contentsOf: url) else { return nil }
        return dict[key] as? String
    }

    static func makeBody(text: String, date: Date = Date()) -> [String: Any] {
        let info = Bundle.main.infoDictionary
        let language = Locale.preferredLanguages.first.map { Locale(identifier: $0).language.languageCode?.identifier ?? $0 } ?? "pt"
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]
        iso.timeZone = TimeZone(identifier: "UTC")
        return ["fields": [
            "texto": ["stringValue": text],
            "app": ["stringValue": Bundle.main.bundleIdentifier ?? "br.com.vanio.walter.app"],
            "versao": ["stringValue": info?["CFBundleShortVersionString"] as? String ?? ""],
            "idioma": ["stringValue": language],
            "plataforma": ["stringValue": "ios"],
            "criado": ["timestampValue": iso.string(from: date)],
        ]]
    }

    static func send(_ rawText: String) async throws {
        guard !hasReachedDailyLimit else { throw Failure.dailyLimit }
        guard let apiKey,
              var components = URLComponents(string: "https://firestore.googleapis.com/v1/projects/\(projectID)/databases/(default)/documents/sugestoes")
        else { throw Failure.network }
        components.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        guard let url = components.url else { throw Failure.network }

        var request = URLRequest(url: url, timeoutInterval: 20)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Bundle.main.bundleIdentifier, forHTTPHeaderField: "X-Ios-Bundle-Identifier")
        request.httpBody = try JSONSerialization.data(withJSONObject: makeBody(text: rawText, date: FeedbackPrompt.agora()))

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { throw Failure.network }
        } catch {
            throw Failure.network
        }
        registerSend()
        FeedbackPrompt.marcarSugestaoEnviada()
        AppAnalytics.log("suggestion_sent")
    }

    // MARK: - Avaliar o app

    /// Primeira avaliação: pedido nativo na janela do app. Nas seguintes o sistema quase nunca
    /// mostra o pedido (limite anual), então abre direto a tela de escrever avaliação na loja.
    @MainActor
    static func rateApp() {
        let first = !FeedbackPrompt.jaAvaliou
        FeedbackPrompt.marcarAvaliou()
        AppAnalytics.log("rate_app_tapped")
        if first, !FeedbackPrompt.pedidoNativoNaSessao,
           let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {
            FeedbackPrompt.pedidoNativoNaSessao = true
            AppStore.requestReview(in: scene)
        } else if let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appStoreID)?action=write-review") {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Apoio ao popup

    /// Há alguma tela cobrindo o app (folha, anúncio em tela cheia, fluxo em andamento)?
    @MainActor
    static var isCoveredByAnotherScreen: Bool {
        let root = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first(where: { $0.activationState == .foregroundActive })?
            .keyWindow?.rootViewController
        return root?.presentedViewController != nil
    }
}

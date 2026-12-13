import Foundation

/// Popup periódico que convida a pessoa a deixar sugestões. Módulo autocontido: guarda tudo
/// em UserDefaults e não depende de telas; quem chama decide onde e quando perguntar.
///
/// Prazos entre popups (contados do último popup mostrado ou da última ação, o que for mais recente):
/// - nunca enviou nem avaliou: 7 dias
/// - enviou sugestão: 30 dias
/// - avaliou 1 vez: 180 dias
/// - avaliou 2 vezes ou mais: 365 dias
enum FeedbackPrompt {
    // MARK: - Constantes

    static let diasSemAcao = 7
    static let diasComSugestao = 30
    static let diasComUmaAvaliacao = 180
    static let diasComVariasAvaliacoes = 365
    static let minimoAberturas = 2

    // MARK: - Dependências (trocáveis nos testes)

    nonisolated(unsafe) static var defaults = UserDefaults.standard
    nonisolated(unsafe) static var agora: () -> Date = { Date() }

    private enum Key {
        static let aberturas = "feedbackPrompt.aberturas"
        static let ultimoPopup = "feedbackPrompt.ultimoPopup"
        static let ultimaSugestao = "feedbackPrompt.ultimaSugestao"
        static let ultimaAvaliacao = "feedbackPrompt.ultimaAvaliacao"
        static let avaliacoes = "feedbackPrompt.avaliacoes"
    }

    // MARK: - Estado da sessão (some ao fechar o app)

    nonisolated(unsafe) private(set) static var abertoNestaSessao = false
    nonisolated(unsafe) private(set) static var mostradoNestaSessao = false
    /// Pedido nativo de avaliação já feito nesta sessão (automático ou pelo botão).
    nonisolated(unsafe) static var pedidoNativoNaSessao = false

    // MARK: - API

    /// Conta 1 abertura por cold start. Chamar uma vez ao abrir o app (repetir na mesma sessão não conta).
    static func registrarAbertura() {
        guard !abertoNestaSessao else { return }
        abertoNestaSessao = true
        defaults.set(defaults.integer(forKey: Key.aberturas) + 1, forKey: Key.aberturas)
    }

    static func deveMostrar() -> Bool {
        guard !mostradoNestaSessao, !pedidoNativoNaSessao else { return false }
        guard defaults.integer(forKey: Key.aberturas) >= minimoAberturas else { return false }
        guard let base = [Key.ultimoPopup, Key.ultimaSugestao, Key.ultimaAvaliacao]
            .compactMap({ defaults.object(forKey: $0) as? Date })
            .max()
        else { return true }
        let limite = Calendar.current.date(byAdding: .day, value: intervaloEmDias, to: base) ?? base
        return agora() >= limite
    }

    /// Qualquer fechamento do popup conta como mostrado e reinicia o intervalo.
    static func marcarMostrado() {
        mostradoNestaSessao = true
        defaults.set(agora(), forKey: Key.ultimoPopup)
    }

    /// Chamar só quando o envio deu certo.
    static func marcarSugestaoEnviada() {
        defaults.set(agora(), forKey: Key.ultimaSugestao)
    }

    /// Chamar quando a pessoa toca em "Avaliar o app" e a chamada de avaliação é disparada.
    static func marcarAvaliou() {
        defaults.set(agora(), forKey: Key.ultimaAvaliacao)
        defaults.set(avaliacoes + 1, forKey: Key.avaliacoes)
    }

    static var avaliacoes: Int { defaults.integer(forKey: Key.avaliacoes) }

    /// O botão "Avaliar o app" do popup só aparece enquanto a pessoa ainda não avaliou.
    static var jaAvaliou: Bool { avaliacoes > 0 }

    static var intervaloEmDias: Int {
        switch avaliacoes {
        case 0: defaults.object(forKey: Key.ultimaSugestao) != nil ? diasComSugestao : diasSemAcao
        case 1: diasComUmaAvaliacao
        default: diasComVariasAvaliacoes
        }
    }

    /// Só para testes.
    static func reiniciarSessao() {
        abertoNestaSessao = false
        mostradoNestaSessao = false
        pedidoNativoNaSessao = false
    }
}

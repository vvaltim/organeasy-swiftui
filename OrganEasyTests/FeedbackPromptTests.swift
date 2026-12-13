import Foundation
import XCTest
@testable import OrganEasy

final class FeedbackPromptTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func setup(_ time: Date) {
        let d = UserDefaults(suiteName: "feedback-tests")!
        d.removePersistentDomain(forName: "feedback-tests")
        FeedbackPrompt.defaults = d
        FeedbackPrompt.agora = { time }
        FeedbackPrompt.reiniciarSessao()
    }

    func testFirstOpenNeverShowsSecondOpenShows() {
        setup(now)
        FeedbackPrompt.registrarAbertura()
        XCTAssertFalse(FeedbackPrompt.deveMostrar())
        FeedbackPrompt.reiniciarSessao()
        FeedbackPrompt.registrarAbertura()
        XCTAssertTrue(FeedbackPrompt.deveMostrar())
    }

    func testOnceAndIntervalsEscalate() {
        setup(now)
        FeedbackPrompt.defaults.set(5, forKey: "feedbackPrompt.aberturas")
        XCTAssertTrue(FeedbackPrompt.deveMostrar())
        FeedbackPrompt.marcarMostrado()
        XCTAssertFalse(FeedbackPrompt.deveMostrar())
        FeedbackPrompt.reiniciarSessao()
        FeedbackPrompt.agora = { self.now.addingTimeInterval(6 * 86_400) }
        XCTAssertFalse(FeedbackPrompt.deveMostrar())
        FeedbackPrompt.agora = { self.now.addingTimeInterval(7 * 86_400) }
        XCTAssertTrue(FeedbackPrompt.deveMostrar())

        FeedbackPrompt.marcarSugestaoEnviada()
        XCTAssertEqual(FeedbackPrompt.intervaloEmDias, 30)
        FeedbackPrompt.marcarAvaliou()
        XCTAssertEqual(FeedbackPrompt.intervaloEmDias, 180)
        XCTAssertTrue(FeedbackPrompt.jaAvaliou)
        FeedbackPrompt.marcarAvaliou()
        XCTAssertEqual(FeedbackPrompt.intervaloEmDias, 365)
    }

    func testNativeReviewInSessionBlocksPrompt() {
        setup(now)
        FeedbackPrompt.defaults.set(3, forKey: "feedbackPrompt.aberturas")
        FeedbackPrompt.pedidoNativoNaSessao = true
        XCTAssertFalse(FeedbackPrompt.deveMostrar())
    }

    func testDailyLimitIsFiveAndResetsNextDay() {
        setup(now)
        let d = FeedbackPrompt.defaults
        d.set("x", forKey: "suggestion.sendDay")
        XCTAssertFalse(SuggestionService.hasReachedDailyLimit)
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        d.set(f.string(from: now), forKey: "suggestion.sendDay")
        d.set(5, forKey: "suggestion.sendCount")
        XCTAssertTrue(SuggestionService.hasReachedDailyLimit)
        FeedbackPrompt.agora = { self.now.addingTimeInterval(86_400) }
        XCTAssertFalse(SuggestionService.hasReachedDailyLimit)
    }

    func testBodyHasExactlySixFields() throws {
        setup(now)
        let body = SuggestionService.makeBody(text: "oi")
        let fields = try XCTUnwrap(body["fields"] as? [String: Any])
        XCTAssertEqual(Set(fields.keys), ["texto", "app", "versao", "idioma", "plataforma", "criado"])
    }
}

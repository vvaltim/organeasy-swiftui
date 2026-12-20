import AppTrackingTransparency
import Foundation
import XCTest
@testable import OrganEasy

final class AdConsentTests: XCTestCase {
    private var status: ATTrackingManager.AuthorizationStatus = .notDetermined

    override func setUp() {
        super.setUp()
        let d = UserDefaults(suiteName: "ad-consent-tests")!
        d.removePersistentDomain(forName: "ad-consent-tests")
        AdConsent.defaults = d
        status = .notDetermined
        AdConsent.trackingStatus = { [unowned self] in self.status }
        AdConsent.resetSessionForTests()
    }

    private func newLaunch() {
        AdConsent.resetSessionForTests()
        AdConsent.registerOpen()
    }

    func testFirstLaunchNeverShowsSecondLaunchShows() {
        newLaunch()
        XCTAssertFalse(AdConsent.shouldShowPopup())
        newLaunch()
        XCTAssertTrue(AdConsent.shouldShowPopup())
    }

    func testOpenCountsOncePerLaunch() {
        newLaunch()
        AdConsent.registerOpen()
        AdConsent.registerOpen()
        XCTAssertEqual(AdConsent.opens, 1)
    }

    func testShownOnlyOnceEvenIfAttStillUndetermined() {
        newLaunch(); newLaunch()
        AdConsent.markShown()
        XCTAssertTrue(AdConsent.shownThisSession)
        newLaunch()
        XCTAssertFalse(AdConsent.shownThisSession)
        XCTAssertFalse(AdConsent.shouldShowPopup())
    }

    func testAnsweredAttSkipsPopup() {
        newLaunch(); newLaunch()
        status = .denied
        XCTAssertFalse(AdConsent.shouldShowPopup())
    }

    func testPersonalizedOnlyWhenAuthorized() {
        for s: ATTrackingManager.AuthorizationStatus in [.notDetermined, .denied, .restricted] {
            status = s
            XCTAssertTrue(AdConsent.nonPersonalized)
        }
        status = .authorized
        XCTAssertFalse(AdConsent.nonPersonalized)
    }
}

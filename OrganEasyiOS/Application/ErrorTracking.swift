import Foundation
import Sentry

/// Sentry (org zapiti, project organeasy): crashes and errors tagged with the step that failed.
/// Release only. No personal data, no screenshots, no amounts, account names or typed text.
enum ErrorTracking {
    /// Public client key (ships inside the app); not a secret.
    private static let dsn = "https://231081f69b45773d51dc1a8b9560b908@o487334.ingest.us.sentry.io/4512642040725504"

    static func start() {
        #if !DEBUG
        guard !ShowcaseMode.isEnabled else { return }
        SentrySDK.start { options in
            options.dsn = dsn
            options.environment = "production"
            options.tracesSampleRate = 0.1
            options.sendDefaultPii = false
            options.enableNetworkBreadcrumbs = false
            options.enableCaptureFailedRequests = false
            #if os(iOS)
            options.attachScreenshot = false
            options.attachViewHierarchy = false
            #endif
        }
        #endif
    }

    /// `step`: purchase, restore, products, login, ads, legacy_import, statement_import.
    /// Offline and cancelled requests are expected and are not reported.
    static func capture(_ error: any Error, step: String) {
        #if !DEBUG
        guard !(error is URLError), !(error is CancellationError) else { return }
        SentrySDK.capture(error: error) { $0.setTag(value: step, key: "step") }
        #endif
    }
}

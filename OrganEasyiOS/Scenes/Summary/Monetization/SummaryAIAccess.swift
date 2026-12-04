import Combine
import Foundation

@MainActor
final class SummaryAIAccess: ObservableObject {
    static let shared = SummaryAIAccess()

    private enum Constants {
        static let unlockDuration: TimeInterval = 30 * 60
    }

    @Published private(set) var unlockedUntil: Date?
    @Published private(set) var isLoadingVideo = false
    @Published private(set) var wasVideoDismissed = false

    /// Buttons that need a video stay off until it is loaded (a failed first load opens them anyway).
    var isRewardedPending: Bool { AdsCoordinator.shared.isRewardedPending }

    private var cancellable: AnyCancellable?

    private init() {
        // Redraw the buttons when the rewarded video finishes loading.
        cancellable = AdsCoordinator.shared.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
    }

    var isUnlocked: Bool {
        if ShowcaseMode.isEnabled { return true }
        guard let unlockedUntil else { return false }
        return unlockedUntil > .now
    }

    func perform(hasAccess: Bool, action: @escaping @MainActor () -> Void) {
        guard !hasAccess else {
            action()
            return
        }

        Task {
            await watchVideo()
            if isUnlocked { action() }
        }
    }

    func watchVideo() async {
        guard !isLoadingVideo else { return }
        isLoadingVideo = true
        wasVideoDismissed = false
        defer { isLoadingVideo = false }

        switch await AdsCoordinator.shared.presentRewarded() {
        case .earned:
            AppAnalytics.log("ad_show", ["format": "rewarded", "placement": "assistant_unlock"])
            AppAnalytics.log("ad_reward", ["placement": "assistant_unlock"])
            unlockedUntil = Date.now.addingTimeInterval(Constants.unlockDuration)
        case .unavailable:
            // No error shown: the reward is granted anyway (ad_unavailable is logged by AdsCoordinator).
            unlockedUntil = Date.now.addingTimeInterval(Constants.unlockDuration)
        case .dismissed:
            AppAnalytics.log("ad_show", ["format": "rewarded", "placement": "assistant_unlock"])
            AppAnalytics.log("ad_offer_declined", ["placement": "assistant_unlock"])
            wasVideoDismissed = true
        }
    }
}

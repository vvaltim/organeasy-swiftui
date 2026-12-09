enum AdUnits {
    #if DEBUG
    static let banner = "ca-app-pub-3940256099942544/2435281174"
    static let rewarded = "ca-app-pub-3940256099942544/1712485313"
    static let interstitial = "ca-app-pub-3940256099942544/4411468910"
    static let appOpen = "ca-app-pub-3940256099942544/5575463023"
    #else
    static let banner = "ca-app-pub-5285996164266896/1952328499"
    static let rewarded = "ca-app-pub-5285996164266896/9301043316"
    static let interstitial = "ca-app-pub-5285996164266896/2774842612"
    static let appOpen = "ca-app-pub-5285996164266896/4718479672"
    #endif
}

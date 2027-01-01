import Foundation

public final class OnboardingState {
    public static let completedKey = "hasCompletedOnboarding"

    private let userDefaults: UserDefaults

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public var hasCompletedOnboarding: Bool {
        get { userDefaults.bool(forKey: Self.completedKey) }
        set { userDefaults.set(newValue, forKey: Self.completedKey) }
    }

    public func markCompleted() {
        hasCompletedOnboarding = true
    }

    public func shouldPresentOnLaunch(snapshot: PermissionSnapshot) -> Bool {
        !hasCompletedOnboarding || !snapshot.accessibilityGranted
    }
}

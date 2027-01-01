import Foundation
import Testing
@testable import ScrollableStatusBar

struct PermissionsTests {
    @Test func settingsURLsPointToExpectedPrivacyPanes() {
        #expect(
            PermissionKind.accessibility.settingsURL.absoluteString
                == "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        )
        #expect(
            PermissionKind.screenRecording.settingsURL.absoluteString
                == "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
        )
    }

    @Test func snapshotReportsIndependentStates() {
        let snapshot = PermissionSnapshot(accessibilityGranted: true, screenRecordingGranted: false)
        #expect(snapshot.isGranted(.accessibility) == true)
        #expect(snapshot.isGranted(.screenRecording) == false)
    }

    @Test func onboardingPresentsOnFirstLaunchEvenIfAccessibilityGranted() {
        let suiteName = "com.psenger.scrollable-statusbar.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = OnboardingState(userDefaults: defaults)
        let snapshot = PermissionSnapshot(accessibilityGranted: true, screenRecordingGranted: true)

        #expect(state.hasCompletedOnboarding == false)
        #expect(state.shouldPresentOnLaunch(snapshot: snapshot) == true)
    }

    @Test func onboardingSkipsPresentationWhenCompletedAndAccessibilityGranted() {
        let suiteName = "com.psenger.scrollable-statusbar.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = OnboardingState(userDefaults: defaults)
        state.markCompleted()

        let withoutScreenRecording = PermissionSnapshot(
            accessibilityGranted: true,
            screenRecordingGranted: false
        )
        #expect(state.hasCompletedOnboarding == true)
        #expect(state.shouldPresentOnLaunch(snapshot: withoutScreenRecording) == false)
    }

    @Test func onboardingPresentsWhenCompletedButAccessibilityRevoked() {
        let suiteName = "com.psenger.scrollable-statusbar.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = OnboardingState(userDefaults: defaults)
        state.markCompleted()

        let revoked = PermissionSnapshot(accessibilityGranted: false, screenRecordingGranted: true)
        #expect(state.shouldPresentOnLaunch(snapshot: revoked) == true)
    }
}

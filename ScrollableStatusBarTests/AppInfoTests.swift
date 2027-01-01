import Testing
@testable import ScrollableStatusBar

struct AppInfoTests {
    @Test func bundleIdentityMatchesSpecification() {
        #expect(AppInfo.displayName == "Scrollable StatusBar")
        #expect(AppInfo.bundleIdentifier == "com.psenger.scrollable-statusbar")
        #expect(AppInfo.minimumOSVersion == "26.0")
    }
}

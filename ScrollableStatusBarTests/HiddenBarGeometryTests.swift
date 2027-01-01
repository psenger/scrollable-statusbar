import XCTest
@testable import ScrollableStatusBar

final class HiddenBarGeometryTests: XCTestCase {
    func testRightEdgeClampingAndVerticalOffset() {
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 870)
        let anchorRect = CGRect(x: 1412, y: 870, width: 28, height: 30)

        let layout = HiddenBarGeometry.panelLayout(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: 260
        )

        XCTAssertFalse(layout.showsScrollChevrons)
        XCTAssertEqual(layout.frame.width, 260)
        XCTAssertEqual(layout.frame.height, HiddenBarGeometry.defaultHeight)
        XCTAssertEqual(layout.frame.maxX, visibleFrame.maxX - HiddenBarGeometry.defaultEdgePadding)
        XCTAssertEqual(
            layout.frame.maxY,
            visibleFrame.maxY - HiddenBarGeometry.defaultVerticalGap
        )
    }

    func testNarrowDisplayClampsWidthAndEnablesOverflowChevrons() {
        let visibleFrame = CGRect(x: 0, y: 0, width: 420, height: 800)
        let anchorRect = CGRect(x: 380, y: 800, width: 28, height: 30)

        let layout = HiddenBarGeometry.panelLayout(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: 900
        )

        XCTAssertTrue(layout.showsScrollChevrons)
        XCTAssertEqual(layout.frame.width, 404)
        XCTAssertEqual(layout.frame.minX, 8)
        XCTAssertEqual(layout.frame.maxX, 412)
    }

    func testSecondaryDisplayUsesNonZeroOrigin() {
        let visibleFrame = CGRect(x: 1512, y: 120, width: 1920, height: 1055)
        let anchorRect = CGRect(x: 3200, y: 1175, width: 24, height: 24)

        let frame = HiddenBarGeometry.panelFrame(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: 300
        )

        XCTAssertTrue(visibleFrame.contains(frame))
        XCTAssertEqual(frame.maxX, anchorRect.maxX)
        XCTAssertEqual(frame.maxY, visibleFrame.maxY - HiddenBarGeometry.defaultVerticalGap)
    }

    func testContentSmallerThanMinWidthUsesMinWidth() {
        let visibleFrame = CGRect(x: 0, y: 0, width: 1280, height: 760)
        let anchorRect = CGRect(x: 1000, y: 760, width: 24, height: 24)

        let layout = HiddenBarGeometry.panelLayout(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: 60
        )

        XCTAssertFalse(layout.showsScrollChevrons)
        XCTAssertEqual(layout.frame.width, HiddenBarGeometry.defaultMinWidth)
    }
}

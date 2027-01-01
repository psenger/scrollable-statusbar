import CoreGraphics

public struct HiddenBarLayout: Equatable, Sendable {
    public let frame: CGRect
    public let showsScrollChevrons: Bool

    public init(frame: CGRect, showsScrollChevrons: Bool) {
        self.frame = frame
        self.showsScrollChevrons = showsScrollChevrons
    }
}

public enum HiddenBarGeometry {
    public static let defaultHeight: CGFloat = 44
    public static let defaultMinWidth: CGFloat = 180
    public static let defaultEdgePadding: CGFloat = 8
    public static let defaultVerticalGap: CGFloat = 6

    public static func panelLayout(
        anchorRect: CGRect,
        visibleFrame: CGRect,
        contentWidth: CGFloat,
        height: CGFloat = defaultHeight,
        minWidth: CGFloat = defaultMinWidth,
        edgePadding: CGFloat = defaultEdgePadding,
        verticalGap: CGFloat = defaultVerticalGap
    ) -> HiddenBarLayout {
        let maxAvailableWidth = max(minWidth, visibleFrame.width - (edgePadding * 2))
        let desiredWidth = max(contentWidth, minWidth)
        let clampedWidth = min(desiredWidth, maxAvailableWidth)
        let showsScrollChevrons = contentWidth > maxAvailableWidth

        let minX = visibleFrame.minX + edgePadding
        let maxX = max(minX, visibleFrame.maxX - edgePadding - clampedWidth)
        let idealX = anchorRect.maxX - clampedWidth
        let clampedX = min(max(idealX, minX), maxX)

        let topAnchor = min(anchorRect.minY, visibleFrame.maxY)
        let idealY = topAnchor - verticalGap - height
        let clampedY = max(visibleFrame.minY + edgePadding, idealY)

        return HiddenBarLayout(
            frame: CGRect(x: clampedX, y: clampedY, width: clampedWidth, height: height),
            showsScrollChevrons: showsScrollChevrons
        )
    }

    public static func panelFrame(
        anchorRect: CGRect,
        visibleFrame: CGRect,
        contentWidth: CGFloat,
        height: CGFloat = defaultHeight,
        minWidth: CGFloat = defaultMinWidth,
        edgePadding: CGFloat = defaultEdgePadding,
        verticalGap: CGFloat = defaultVerticalGap
    ) -> CGRect {
        panelLayout(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: contentWidth,
            height: height,
            minWidth: minWidth,
            edgePadding: edgePadding,
            verticalGap: verticalGap
        ).frame
    }
}

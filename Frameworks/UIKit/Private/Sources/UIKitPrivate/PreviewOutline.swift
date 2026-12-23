// The outline a preview of a run of text gets: each line's rectangle, grown
// on every side and rounded.

/// A rounded rectangle, in a view's coordinates.
public struct PreviewRoundedRect: Equatable, Sendable {
    public var rect: LayoutRect
    public var cornerRadius: Double

    public init(rect: LayoutRect, cornerRadius: Double) {
        self.rect = rect
        self.cornerRadius = cornerRadius
    }
}

public enum PreviewOutline {
    /// How far a text line's outline reaches past the line, across and up
    /// and down.
    ///
    /// QUIRK: lines grow by 14 points across and 10 up and down, whatever
    /// their height, with corners of radius 13; observed through
    /// -[UIPreviewParameters initWithTextLineRects:] on Mac Catalyst 27.0,
    /// pinned by previewOutlineOfTextLines.
    public static let horizontalPadding = 14.0
    public static let verticalPadding = 10.0
    public static let cornerRadius = 13.0

    /// The outlines for the lines, in order; none for no lines, and none for
    /// a line with no area.
    public static func textLines(_ lines: [LayoutRect]) -> [PreviewRoundedRect] {
        lines.filter { $0.width > 0 || $0.height > 0 }.map { line in
            let grown = LayoutRect(x: line.x - horizontalPadding, y: line.y - verticalPadding,
                                   width: line.width + 2 * horizontalPadding, height: line.height + 2 * verticalPadding)
            return PreviewRoundedRect(rect: grown, cornerRadius: min(cornerRadius, min(grown.width, grown.height) / 2))
        }
    }

    /// The rectangle that holds every outline; nil for none.
    public static func bounds(_ outlines: [PreviewRoundedRect]) -> LayoutRect? {
        guard let first = outlines.first else { return nil }
        var minX = first.rect.x, minY = first.rect.y
        var maxX = first.rect.x + first.rect.width, maxY = first.rect.y + first.rect.height
        for outline in outlines.dropFirst() {
            minX = min(minX, outline.rect.x)
            minY = min(minY, outline.rect.y)
            maxX = max(maxX, outline.rect.x + outline.rect.width)
            maxY = max(maxY, outline.rect.y + outline.rect.height)
        }
        return LayoutRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}

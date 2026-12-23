import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a content-unavailable view puts its image, texts and buttons.
///
/// The rules come from frames measured on Mac Catalyst 27 with the empty, loading and search
/// configurations in a view 320 by 480 points:
///
/// - The parts stack down the view in order (image, text, secondary text, button, secondary
///   button), each kind of neighbour with its own padding between them.
/// - The stack is centred down the space inside the margins, or starts at the top margin when it
///   is taller than that space.
/// - Centred, each part is centred across the space inside the margins; natural, each starts at
///   the leading margin.
/// - The fitting size is the margins plus the widest part and the height of the stack.
public enum ContentUnavailableLayout {
    /// The kinds of part, in the order they stack.
    public enum Part: Int, Sendable, CaseIterable {
        case image, text, secondaryText, button, secondaryButton
    }

    /// The spaces between neighbours.
    public struct Padding: Sendable {
        public var imageToText: CGFloat
        public var textToSecondaryText: CGFloat
        public var textToButton: CGFloat
        public var buttonToSecondaryButton: CGFloat

        public init(imageToText: CGFloat, textToSecondaryText: CGFloat, textToButton: CGFloat, buttonToSecondaryButton: CGFloat) {
            self.imageToText = imageToText
            self.textToSecondaryText = textToSecondaryText
            self.textToButton = textToButton
            self.buttonToSecondaryButton = buttonToSecondaryButton
        }

        /// The space above a part, after the part shown before it.
        func between(_ above: Part, _ below: Part) -> CGFloat {
            switch (above, below) {
            case (.image, _): return imageToText
            case (.text, .secondaryText): return textToSecondaryText
            case (.button, .secondaryButton): return buttonToSecondaryButton
            default: return textToButton
            }
        }
    }

    /// The result: a frame for each part shown, and the size that fits them.
    public struct Placement: Sendable {
        public var frames: [Part: CGRect]
        public var fittingSize: CGSize
    }

    /// Places the parts shown, given each one's size, in bounds with margins.
    ///
    /// - Parameters:
    ///   - sizes: The size of each part shown; a part left out is not shown.
    ///   - centered: Whether the parts are centred across, rather than at the leading margin.
    public static func place(_ sizes: [Part: CGSize], padding: Padding,
                             margins: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat),
                             centered: Bool, in bounds: CGRect) -> Placement {
        let shown = Part.allCases.filter { sizes[$0] != nil }
        var height: CGFloat = 0
        var widest: CGFloat = 0
        var previous: Part?
        for part in shown {
            if let previous { height += padding.between(previous, part) }
            height += sizes[part]!.height
            widest = max(widest, sizes[part]!.width)
            previous = part
        }
        let inner = CGRect(x: bounds.minX + margins.leading, y: bounds.minY + margins.top,
                           width: max(0, bounds.width - margins.leading - margins.trailing),
                           height: max(0, bounds.height - margins.top - margins.bottom))
        var y = inner.minY + max(0, (inner.height - height) / 2)
        var frames: [Part: CGRect] = [:]
        previous = nil
        for part in shown {
            if let previous { y += padding.between(previous, part) }
            let size = sizes[part]!
            let x = centered ? inner.minX + (inner.width - size.width) / 2 : inner.minX
            frames[part] = CGRect(x: x, y: y, width: size.width, height: size.height)
            y += size.height
            previous = part
        }
        return Placement(frames: frames, fittingSize: CGSize(width: widest + margins.leading + margins.trailing,
                                                             height: height + margins.top + margins.bottom))
    }
}

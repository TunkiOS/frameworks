import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a search bar's parts go: a prompt row on top, then the field with
/// an optional cancel button after it, then an optional row of scope
/// buttons sharing the width equally.
public enum SearchBarLayout {
    /// The field's height within its row.
    public static let fieldHeight: CGFloat = 36
    /// The margin around the field and the scope row.
    public static let margin: CGFloat = 8

    /// The frames of a search bar's parts.
    public struct Frames: Equatable, Sendable {
        /// The prompt's row, when there is a prompt.
        public var prompt: CGRect?
        /// The search field.
        public var field: CGRect
        /// The cancel button, when it shows.
        public var cancel: CGRect?
        /// The scope buttons, in order; empty when the scope bar is hidden.
        public var scopeButtons: [CGRect]
    }

    /// The height of a bar with or without a prompt and a scope row.
    public static func height(prompt: Bool, scopeBar: Bool) -> CGFloat {
        BarSizes.searchBar + (prompt ? BarSizes.prompt : 0) + (scopeBar ? BarSizes.scopeBar : 0)
    }

    /// Lays out a bar of a width. `cancelWidth` is the cancel button's width
    /// when it shows; `scopeCount` the number of scope buttons shown.
    public static func frames(width: CGFloat, prompt: Bool, cancelWidth: CGFloat?, scopeCount: Int) -> Frames {
        var y: CGFloat = 0
        var promptRow: CGRect?
        if prompt {
            promptRow = CGRect(x: 0, y: 0, width: width, height: BarSizes.prompt)
            y += BarSizes.prompt
        }
        let fieldY = y + (BarSizes.searchBar - fieldHeight) / 2
        var fieldWidth = max(width - 2 * margin, 0)
        var cancel: CGRect?
        if let cancelWidth {
            fieldWidth = max(fieldWidth - cancelWidth - margin, 0)
            cancel = CGRect(x: margin + fieldWidth + margin, y: fieldY, width: cancelWidth, height: fieldHeight)
        }
        let field = CGRect(x: margin, y: fieldY, width: fieldWidth, height: fieldHeight)
        y += BarSizes.searchBar
        var buttons: [CGRect] = []
        if scopeCount > 0 {
            let rowWidth = max(width - 2 * margin, 0)
            let each = rowWidth / CGFloat(scopeCount)
            let rowY = y + (BarSizes.scopeBar - fieldHeight) / 2
            for index in 0..<scopeCount {
                buttons.append(CGRect(x: margin + CGFloat(index) * each, y: rowY, width: each, height: fieldHeight))
            }
        }
        return Frames(prompt: promptRow, field: field, cancel: cancel, scopeButtons: buttons)
    }
}

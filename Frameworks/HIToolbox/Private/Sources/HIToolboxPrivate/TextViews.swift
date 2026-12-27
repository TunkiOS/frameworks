// The text view: the data tags it has, and how it scrolls. HITextViews.h says
// what the view does. Its text is a text object's, which the C interface
// keeps.

import GraphiteControls
import GraphiteCore
import GraphiteViews

/// The data tags of a text view, the edit text control's of the same names.
public enum TextViewTag {
    /// kControlEditTextInsertCFStringRefTag: text to put in place of the
    /// selection. It can only be set.
    public static let insert: UInt32 = 0x696E_6366

    static func shape(of tag: UInt32) -> ControlDataTag.Shape {
        switch tag {
        case ControlDataTag.cfString, insert: return .pointer
        case EditTextTag.selection, EditTextTag.characterCount: return .fixed(size: 4)
        default: return .unsupported
        }
    }

    /// A ControlEditTextSelectionRec's offsets, the lower first.
    public static func range(_ record: [UInt8]) -> Range<Int>? {
        guard record.count == 4 else { return nil }
        let (start, end) = record.withUnsafeBytes {
            (max(0, Int($0.loadUnaligned(as: Int16.self))), max(0, Int($0.loadUnaligned(fromByteOffset: 2, as: Int16.self))))
        }
        return min(start, end) ..< max(start, end)
    }

    public static func record(_ range: Range<Int>) -> [UInt8] {
        [range.lowerBound, range.upperBound].map { Int16(clamping: $0) }.withUnsafeBytes { Array($0) }
    }
}

/// Where a text view's text is, in the window's content.
public struct TextViewPlace: Equatable, Sendable {
    public var view: Rect
    /// The corner the text is laid out from, above or left of the view's once
    /// it has scrolled.
    public var top: Int
    public var left: Int

    public init(view: Rect, top: Int, left: Int) {
        self.view = view
        self.top = top
        self.left = left
    }

    /// The same text in a view that moved or has another size: it keeps how
    /// far it has scrolled.
    public func moved(to new: Rect) -> TextViewPlace {
        TextViewPlace(view: new, top: top + Int(new.top) - Int(view.top), left: left + Int(new.left) - Int(view.left))
    }

    /// What a scroll view is told of text this wide and high.
    public func extent(width: Int, height: Int, lineHeight: Int) -> ScrollExtent {
        let seen = ViewSize(width: Double(Int(view.right) - Int(view.left)), height: Double(Int(view.bottom) - Int(view.top)))
        return ScrollExtent(image: ViewSize(width: max(Double(width), seen.width), height: max(Double(height), seen.height)), view: seen,
                            line: ViewSize(width: Double(lineHeight), height: Double(lineHeight)),
                            origin: ViewPoint(x: Double(Int(view.left) - left), y: Double(Int(view.top) - top)))
    }

    /// How far down and right the text moves to show from a place.
    public func distance(to origin: ViewPoint) -> (down: Int, right: Int) {
        func whole(_ value: Double) -> Int { value.isFinite ? Int(max(-1e6, min(1e6, value.rounded()))) : 0 }
        return (Int(view.top) - whole(origin.y) - top, Int(view.left) - whole(origin.x) - left)
    }
}

public extension ControlModel {
    var isTextView: Bool { custom == nil && control.kind == .textView }
}

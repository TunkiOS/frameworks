import Foundation
import CoreText
import AppKitPrivate

// The tabs of a paragraph as Core Text takes them, and the lines that end because a tab has no room on them.

extension TabStops {
    /// The stops of a paragraph style, and the distance of those after them.
    init(_ style: NSParagraphStyle, inLayoutManager: Bool) {
        self.init(locations: style.tabStops.map { Double($0.location) }, interval: Double(style.defaultTabInterval), measuresFromLast: !inLayoutManager)
    }
}

private extension NSTextAlignment {
    var coreText: CTTextAlignment {
        switch self {
        case .left: .left
        case .right: .right
        case .center: .center
        case .justified: .justified
        default: .natural
        }
    }
}

/// A Core Text paragraph style with the tab stops of a paragraph; nil for one that has the stops it began with, which are
/// Core Text's too.
func tabStyle(of style: NSParagraphStyle?, inLayoutManager: Bool) -> CTParagraphStyle? {
    guard let style, style.defaultTabInterval > 0 || style.tabStops != NSParagraphStyle.default.tabStops else { return nil }
    var stops = style.tabStops.map { CTTextTabCreate($0.alignment.coreText, Double($0.location), $0.options as CFDictionary) }
    // Core Text measures the interval from the last stop, so that the first one it makes is given as well.
    if inLayoutManager, let made = TabStops(style, inLayoutManager: true).firstMade { stops.append(CTTextTabCreate(.natural, made, nil)) }
    var tabs = stops as CFArray, interval = style.defaultTabInterval
    return withUnsafePointer(to: &tabs) { tabs in
        withUnsafePointer(to: &interval) { interval in
            let settings = [CTParagraphStyleSetting(spec: .tabStops, valueSize: MemoryLayout<CFArray>.size, value: tabs),
                            CTParagraphStyleSetting(spec: .defaultTabInterval, valueSize: MemoryLayout<CGFloat>.size, value: interval)]
            return CTParagraphStyleCreate(settings, settings.count)
        }
    }
}

/// The tabs on a line being laid out.
struct LineTabs {
    let stops: TabStops
    let typesetter: CTTypesetter
    let text: NSString
    /// How far from the start of its stops the line begins.
    let origin: CGFloat

    /// How much of a line that begins at a unit and would take `count` of them it takes when a tab has no stop in its room: the
    /// line ends before the tab, and the tab is a line of its own with the spaces after it. Nil when every tab has its stop.
    ///
    /// QUIRK: the tab stands alone even where it was the line's first; observed on macOS 27.0, pinned by TabLayoutTests.
    func countWithoutRoom(from start: Int, count: Int, room: CGFloat) -> (count: Int, isTab: Bool)? {
        var at = start
        while at < start + count {
            let found = text.range(of: "\t", options: .literal, range: NSRange(location: at, length: start + count - at))
            guard found.location != NSNotFound else { return nil }
            let before = found.location - start
            let width = before > 0 ? CTLineGetTypographicBounds(line(from: start, count: before), nil, nil, nil) : 0
            guard let stop = stops.next(after: Double(origin) + width), stop <= Double(origin + room) + 0.0001 else {
                if before > 0 { return (before, false) }
                var end = found.location + 1
                while end < start + count, text.character(at: end) == 0x20 { end += 1 }
                return (end - start, true)
            }
            at = NSMaxRange(found)
        }
        return nil
    }

    /// Whether nothing but white space is between two places.
    func isBlank(_ from: Int, to end: Int) -> Bool { (from..<end).allSatisfy { [0x20, 0x09].contains(text.character(at: $0)) } }

    /// The width of a tab with no room and the spaces after it.
    /// QUIRK: a tab that is a line of its own takes one point of it, or none when there are spaces; observed on macOS 27.0,
    /// pinned by TabLayoutTests.
    func widthOfTab(at start: Int, count: Int) -> CGFloat {
        guard count > 1 else { return 1 }
        return CTLineGetTypographicBounds(CTTypesetterCreateLine(typesetter, CFRange(location: start + 1, length: count - 1)), nil, nil, nil)
    }

    /// A line of the text whose tabs go to stops measured from the paragraph's edge.
    func line(from start: Int, count: Int) -> CTLine {
        CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: start, length: count), Double(origin))
    }
}

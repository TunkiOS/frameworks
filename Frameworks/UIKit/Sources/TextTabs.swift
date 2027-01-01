import Foundation
import CoreText
import UIKitPrivate

// The tabs of a paragraph as Core Text takes them, and the lines that end because a tab has no room on them.

extension TabStops {
    /// The stops of a paragraph style, and the distance of those after them.
    init(_ stops: [NSTextTab], interval: CGFloat, asTextKit1: Bool) {
        self.init(locations: stops.map { Double($0.location) }, interval: Double(interval), measuresFromLast: !asTextKit1)
    }
}

private extension NSTextAlignment {
    /// The same alignment for Core Text, whose numbers differ from AppKit's.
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

/// A Core Text paragraph style with the way a paragraph runs, by which the runs of its lines are ordered, and its tab stops;
/// nil for one whose style leaves the first to its text and has the stops it began with, as Core Text does without a style.
/// - Parameters:
///   - asTextKit1: whether the stops an interval makes are measured from the start of the line.
///   - end: where the last stop may be; the tabs after it have none then. Nil for no end.
func coreTextStyle(of style: NSParagraphStyle, asTextKit1: Bool = false, endingAt end: CGFloat? = nil) -> CTParagraphStyle? {
    let hasStops = end != nil || style.defaultTabInterval > 0 || style.tabStops != NSParagraphStyle.default.tabStops
    guard hasStops || style.baseWritingDirection != .natural else { return nil }
    var direction: CTWritingDirection = style.baseWritingDirection == .rightToLeft ? .rightToLeft : style.baseWritingDirection == .leftToRight ? .leftToRight : .natural
    var interval = style.defaultTabInterval
    var stops = (style.tabStops ?? []).map { stop in
        CTTextTabCreate(stop.alignment.coreText, Double(stop.location), stop.options as CFDictionary)
    }
    // Core Text measures the interval from the last stop, so that the first one it makes is given as well.
    let made = TabStops(style.tabStops ?? [], interval: style.defaultTabInterval, asTextKit1: asTextKit1)
    if let end {
        // A stop that is given after one past the end is reached by no tab before the end either.
        stops = Array(stops.prefix { CTTextTabGetLocation($0) <= Double(end) })
        if stops.count == made.locations.count {
            var next = made.firstMade
            // A thousand stops reach past any line that has room for them to be told apart.
            while let stop = next, stop <= Double(end), stops.count < made.locations.count + 1000 {
                stops.append(CTTextTabCreate(.natural, stop, nil))
                next = stop + made.interval
            }
        }
        interval = 0
    } else if asTextKit1, let first = made.firstMade {
        stops.append(CTTextTabCreate(.natural, first, nil))
    }
    var tabs = stops as CFArray
    return withUnsafePointer(to: &direction) { direction in
        withUnsafePointer(to: &tabs) { tabs in
            withUnsafePointer(to: &interval) { interval in
                var settings = [CTParagraphStyleSetting(spec: .baseWritingDirection, valueSize: MemoryLayout<CTWritingDirection>.size, value: direction)]
                if hasStops {
                    settings.append(CTParagraphStyleSetting(spec: .tabStops, valueSize: MemoryLayout<CFArray>.size, value: tabs))
                    settings.append(CTParagraphStyleSetting(spec: .defaultTabInterval, valueSize: MemoryLayout<CGFloat>.size, value: interval))
                }
                return CTParagraphStyleCreate(settings, settings.count)
            }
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

    /// The first tab of a part of the text that begins a line that has no stop before an end, where there is one, or none at all.
    /// Where one has none, neither have those after it, so that the line is measured up to a few of its tabs only.
    func firstWithoutRoom(in line: NSRange, end: CGFloat?) -> Int? {
        func hasRoom(_ tab: Int) -> Bool {
            let before = tab - line.location
            let width = before > 0 ? CTLineGetTypographicBounds(CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: line.location, length: before), Double(origin)), nil, nil, nil) : 0
            guard let stop = stops.next(after: Double(origin) + width) else { return false }
            return end.map { stop <= Double($0) + 0.0001 } ?? true
        }
        let tabs = (line.location..<NSMaxRange(line)).filter { text.character(at: $0) == 0x09 }
        guard let last = tabs.last, !hasRoom(last) else { return nil }
        // Between the last tab known to have room and the first known to have none.
        var (low, high) = (-1, tabs.count - 1)
        while high - low > 1 {
            let middle = (low + high) / 2
            if hasRoom(tabs[middle]) { low = middle } else { high = middle }
        }
        return tabs[high]
    }

    /// The end of the spaces after a tab.
    func endOfSpaces(after tab: Int, limit: Int) -> Int {
        var end = tab + 1
        while end < limit, text.character(at: end) == 0x20 { end += 1 }
        return end
    }

    /// Whether nothing but white space is between two places.
    func isBlank(_ from: Int, to end: Int) -> Bool { (from..<end).allSatisfy { [0x20, 0x09].contains(text.character(at: $0)) } }
}

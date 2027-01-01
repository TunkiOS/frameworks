import Foundation
import CoreText
import UIKitPrivate

// What the control characters of a layout manager's text do: tabs, breaks and characters without a look, with what the
// manager's delegate makes of them. Observed with `NSLayoutManager` and a delegate that answers
// `layoutManager(_:shouldUse:forControlCharacterAt:)` on Mac Catalyst 27.0, pinned by runControlCharacterTests.

/// The control characters that do something other than Core Text has them do.
struct TextControls {
    /// What a character is while the text is laid out. Each stands for one unit, so that places in the text stay.
    private enum Stand {
        /// Nothing that takes room.
        case nothing
        case tab
        case lineBreak
        case paragraphBreak
        /// Room of a width the delegate gives for each line it may be on.
        case room
    }

    private var stands: [Int: Stand] = [:]
    /// The characters that end the text of a container.
    private(set) var containerBreaks: Set<Int> = []
    /// The widths the delegate gave, by the characters they are for.
    var widths: [Int: CGFloat] = [:]
    /// The characters the delegate is to be asked the width of, in their order.
    private(set) var rooms: [Int] = []

    /// The tabs alone on a line that take no room, since no stop of theirs is on it.
    var collapsedTabs: Set<Int> = []
    /// The room of the tabs on a line on which one of them closes because the text after it is too long to end at its stop.
    var tabRooms: [Int: CGFloat] = [:]
    /// The stops of a paragraph that is one unbroken line with tabs past the end of it: those before its end, and no more.
    /// Core Text gives a tab with no stop left no room.
    struct CutStops {
        var range: NSRange
        var end: CGFloat
        var style: CTParagraphStyle?
    }
    /// The paragraphs that have such stops, by where they start.
    var cutStops: [Int: CutStops] = [:]

    var isEmpty: Bool { stands.isEmpty && collapsedTabs.isEmpty && tabRooms.isEmpty && cutStops.isEmpty }

    /// The action of a character, nil where it is no control character.
    private static func action(of unit: unichar) -> NSLayoutManager.ControlCharacterAction? {
        switch unit {
        case 0x09: return .horizontalTab
        case 0x0A, 0x0D, 0x2029: return [.lineBreak, .paragraphBreak]
        case 0x0B, 0x85, 0x2028: return .lineBreak
        case 0x0C: return [.lineBreak, .containerBreak]
        default:
            guard let scalar = Unicode.Scalar(unit) else { return nil }
            return [.control, .format].contains(scalar.properties.generalCategory) ? .zeroAdvancement : nil
        }
    }

    /// Reads a text's control characters and asks for the action of each.
    ///
    /// QUIRK: only a character that breaks the line by itself can break anything: a tab that is to end a line, a
    /// paragraph or a container takes no room and ends nothing. A break that is to end the paragraph and not the line
    /// ends neither; one that ends the line alone goes on with the paragraph, without its spacing. A carriage
    /// return with a line feed is asked about once. A form feed moves the text after it to the next container by
    /// itself. Observed as the rest of this file.
    init(_ text: NSString, asking: ((Int, NSLayoutManager.ControlCharacterAction) -> NSLayoutManager.ControlCharacterAction?)?) {
        var index = 0
        while index < text.length {
            defer { index += 1 }
            let unit = text.character(at: index)
            guard unit < 0x20 || unit >= 0x7F, let own = Self.action(of: unit) else { continue }
            let isPair = unit == 0x0D && index + 1 < text.length && text.character(at: index + 1) == 0x0A
            let action = asking?(index, own) ?? own
            let last = isPair ? index + 1 : index
            defer { index = last }
            if own.contains(.containerBreak) || own.contains(.lineBreak) && action.contains(.containerBreak) {
                stands[last] = action.contains(.containerBreak) || action.contains(.lineBreak) ? .lineBreak : stand(action)
                if action.contains(.containerBreak) { containerBreaks.insert(last) }
            } else if action == own {
                // Core Text does the rest by itself.
                if unit == 0x0B || unit == 0x85 { stands[index] = .lineBreak }
                continue
            } else if own.contains(.lineBreak), action.contains(.lineBreak) {
                stands[last] = action.contains(.paragraphBreak) ? .paragraphBreak : .lineBreak
            } else {
                stands[last] = stand(action)
            }
            // A tab or a room stands in place of each of the two.
            if isPair { stands[index] = stands[last] == .tab || stands[last] == .room ? stands[last] : .nothing }
            for each in index...last where stands[each] == .room { rooms.append(each) }
        }
    }

    private func stand(_ action: NSLayoutManager.ControlCharacterAction) -> Stand {
        action.contains(.horizontalTab) ? .tab : action.contains(.whitespace) ? .room : .nothing
    }

    /// The text for Core Text with each character as what it stands for, in the widths given so far; one without a width yet
    /// is wider than any line.
    func standing(in text: NSAttributedString, toBreak: Bool = false) -> NSAttributedString {
        guard !isEmpty else { return text }
        let result = NSMutableAttributedString(attributedString: text)
        var places = TextAttachmentPlaces()
        for (index, room) in tabRooms.merging(collapsedTabs.map { ($0, 0) }, uniquingKeysWith: { $1 }) {
            // A vertical tab keeps what is on each side of it apart where text runs both ways, as a tab does, but ends a line.
            // A unit separator does not, and has no glyph.
            places.bounds[index] = CGRect(x: 0, y: 0, width: room, height: 0)
            result.replaceCharacters(in: NSRange(location: index, length: 1), with: toBreak ? "\u{1F}" : "\u{0B}")
        }
        for (index, stand) in stands {
            let unit: String
            switch stand {
            case .tab: unit = "\t"
            case .lineBreak: unit = "\u{2028}"
            case .paragraphBreak: unit = "\n"
            case .nothing, .room:
                unit = "\u{FFFC}"
                places.bounds[index] = CGRect(x: 0, y: 0, width: stand == .room ? widths[index] ?? 1e6 : 0, height: 0)
            }
            result.replaceCharacters(in: NSRange(location: index, length: 1), with: unit)
        }
        for cut in cutStops.values {
            guard let style = cut.style else { continue }
            result.addAttribute(NSAttributedString.Key(kCTParagraphStyleAttributeName as String), value: style, range: cut.range)
        }
        return places.making(roomIn: result)
    }
}

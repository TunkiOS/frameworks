import Foundation
import Testing
import UIKitPrivate

private func stroke(_ usage: Int, _ characters: String, _ plain: String? = nil, _ modifiers: Int = 0) -> KeyStroke {
    KeyStroke(usage: usage, characters: characters, plain: plain ?? characters, modifiers: modifiers)
}

@Test func keyStrokeMatches() {
    let command = KeyStroke.command, shift = KeyStroke.shift
    let commandK = stroke(0x0E, "k", nil, command)
    #expect(commandK.matches(input: "k", modifiers: command))
    #expect(commandK.matches(input: "K", modifiers: command))
    #expect(!commandK.matches(input: "k", modifiers: 0))
    #expect(!commandK.matches(input: "j", modifiers: command))
    #expect(!commandK.matches(input: "", modifiers: command))
    #expect(!stroke(0x0E, "K", "k", command | shift).matches(input: "k", modifiers: command))
    #expect(!stroke(0x0E, "K", "k", command | shift).matches(input: "K", modifiers: command))
    #expect(stroke(0x0E, "K", "k", command | shift).matches(input: "k", modifiers: command | shift))
    #expect(!stroke(0x04, "A", "a", shift).matches(input: "a", modifiers: 0))
    // Caps lock and the keypad do not count, on either side.
    #expect(stroke(0x0E, "k", nil, command | KeyStroke.alphaShift).matches(input: "k", modifiers: command))
    #expect(commandK.matches(input: "k", modifiers: command | KeyStroke.alphaShift))
    #expect(stroke(0x52, "\u{F700}", "UIKeyInputUpArrow", KeyStroke.numericPad).matches(input: "UIKeyInputUpArrow", modifiers: 0))
    // A character that needs Shift is matched with and without naming it.
    let brace = stroke(0x2F, "{", "[", command | shift)
    #expect(brace.matches(input: "{", modifiers: command))
    #expect(brace.matches(input: "{", modifiers: command | shift))
    #expect(brace.matches(input: "[", modifiers: command | shift))
    #expect(!brace.matches(input: "[", modifiers: command))
}

@Test func keyStrokeEdits() {
    #expect(stroke(0x04, "a").edit == .insert("a"))
    #expect(stroke(0x04, "å", "a", KeyStroke.alternate).edit == .insert("å"))
    #expect(stroke(0x28, "\r").edit == .insert("\n"))
    #expect(stroke(0x2B, "\t").edit == .insert("\t"))
    #expect(stroke(0x2A, "\u{7F}", "\u{8}").edit == .deleteBackward)
    #expect(stroke(0x29, "\u{1B}", "UIKeyInputEscape").edit == nil)
    #expect(stroke(0x3A, "\u{F704}", "UIKeyInputF1").edit == nil)
    #expect(stroke(0xE1, "", "", KeyStroke.shift).edit == nil)
    #expect(stroke(0x04, "a", nil, KeyStroke.command).edit == nil)
    #expect(stroke(0x04, "a", nil, KeyStroke.control).edit == nil)
    #expect(stroke(0x50, "\u{F702}", "UIKeyInputLeftArrow").edit == .move(.left, by: .character, extending: false))
    #expect(stroke(0x4F, "", "UIKeyInputRightArrow", KeyStroke.alternate | KeyStroke.shift).edit == .move(.right, by: .word, extending: true))
    #expect(stroke(0x50, "", "UIKeyInputLeftArrow", KeyStroke.command).edit == .move(.left, by: .line, extending: false))
    #expect(stroke(0x50, "", "UIKeyInputLeftArrow", KeyStroke.control).edit == nil)
}

@Test func keyRepeats() {
    #expect(!stroke(0x05, "b").repeatsInText && !stroke(0x1E, "1").repeatsInText)
    #expect(stroke(0x2C, " ").repeatsInText && stroke(0x2A, "\u{7F}", "\u{8}").repeatsInText && stroke(0x50, "").repeatsInText)
    #expect(!stroke(0x29, "\u{1B}", "UIKeyInputEscape").repeatsInText)
    var held = KeyRepeat(downAt: 10)
    let times = [10.4, 10.5, 10.55, 10.585, 10.6, 11, 11.005, 11.011]
    #expect(times.map { held.isDue(at: $0) } == [false, true, false, true, false, true, false, true])
}

private func candidate(_ id: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat = 80, _ height: CGFloat = 40, group: String = "",
                       priority: Int = 0, guide: Bool = false) -> FocusCandidate<String> {
    FocusCandidate(id: id, frame: CGRect(x: x, y: y, width: width, height: height), group: group, priority: priority, isGuide: guide)
}

@Test func focusFollowsArrows() {
    let grid = [candidate("a", 0, 0), candidate("b", 100, 0), candidate("c", 200, 0), candidate("d", 0, 100), candidate("e", 110, 100)]
    func move(_ from: String, _ direction: FocusDirection) -> String? {
        FocusSearch.nearest(from: grid.first { $0.id == from }!.frame, excluding: from, direction: direction, among: grid)
    }
    #expect(move("a", .right) == "b" && move("b", .right) == "c" && move("c", .right) == nil)
    #expect(move("c", .left) == "b" && move("a", .left) == nil)
    #expect(move("b", .down) == "e" && move("e", .up) == "b" && move("d", .up) == "a")
    // Nothing is straight below c: e is off to its side.
    #expect(move("c", .down) == nil)
    #expect(move("a", .next) == nil)
    // Of two equally near ones, the better aligned.
    let pair = [candidate("low", 100, 30), candidate("high", 100, -5)]
    #expect(FocusSearch.nearest(from: CGRect(x: 0, y: 0, width: 80, height: 40), excluding: nil, direction: .right, among: pair) == "high")
}

@Test func focusReadingOrder() {
    let items = [candidate("d", 0, 100), candidate("c", 200, 4), candidate("a", 0, 0), candidate("b", 100, 8)]
    #expect(FocusSearch.readingOrder(items).map(\.id) == ["a", "b", "c", "d"])
    #expect(FocusSearch.readingOrder(items, rightToLeft: true).map(\.id) == ["c", "b", "a", "d"])
}

@Test func focusGoesRoundGroups() {
    let items = [candidate("a", 0, 0, group: "one"), candidate("b", 100, 0, group: "one"),
                 candidate("c", 0, 100, group: "two"), candidate("d", 100, 100, group: "two", priority: 2000),
                 candidate("guide", 0, 50, group: "zero", guide: true), candidate("e", 0, 200, group: "three")]
    #expect(FocusSearch.acrossGroups(from: "one", forward: true, among: items) == "d")
    #expect(FocusSearch.acrossGroups(from: "two", forward: true, among: items) == "e")
    #expect(FocusSearch.acrossGroups(from: "three", forward: true, among: items) == "a")
    #expect(FocusSearch.acrossGroups(from: "one", forward: false, among: items) == "e")
    #expect(FocusSearch.acrossGroups(from: "unknown", forward: true, among: items) == "a")
    #expect(FocusSearch.acrossGroups(from: nil, forward: false, among: items) == "e")
    #expect(FocusSearch.acrossGroups(from: "one", forward: true, among: Array(items.prefix(2))) == nil)
    #expect(FocusSearch.entry(of: [FocusCandidate<String>]()) == nil)
}

@Test func hoverComesAndGoes() {
    var hover = HoverTracking<Int>()
    #expect(hover.update(over: [1]) == .init(left: [], stayed: [], entered: [1]))
    #expect(hover.update(over: [2, 1]) == .init(left: [], stayed: [1], entered: [2]))
    #expect(hover.update(over: [3]) == .init(left: [1, 2], stayed: [], entered: [3]))
    #expect(hover.active == [3])
    #expect(hover.update(over: []) == .init(left: [3], stayed: [], entered: []))
}

@Test func scrollInputSumsUp() {
    #expect(ScrollInput.mask(1, takes: true) && !ScrollInput.mask(1, takes: false))
    #expect(ScrollInput.mask(2, takes: false) && !ScrollInput.mask(2, takes: true) && !ScrollInput.mask(0, takes: true))
    var scroll = ScrollInput()
    scroll.move(by: CGPoint(x: 0, y: -10), at: 1)
    #expect(scroll.velocity == .zero && scroll.translation == CGPoint(x: 0, y: -10))
    scroll.move(by: CGPoint(x: 4, y: -20), at: 1.5)
    #expect(scroll.translation == CGPoint(x: 4, y: -30) && scroll.velocity == CGPoint(x: 8, y: -40))
}

@Test func returnAndSpaceAreKeysOfTheirOwn() {
    func stroke(_ usage: Int, _ modifiers: Int = 0) -> KeyStroke { KeyStroke(usage: usage, characters: "", plain: "", modifiers: modifiers) }
    #expect(stroke(0x28).isReturn && stroke(0x58).isReturn && !stroke(0x2C).isReturn)
    #expect(stroke(0x2C).isSpace && !stroke(0x28).isSpace)
    #expect(stroke(0x28).isPlain && stroke(0x58, KeyStroke.numericPad | KeyStroke.alphaShift).isPlain)
    #expect(!stroke(0x28, KeyStroke.shift).isPlain && !stroke(0x28, KeyStroke.command).isPlain)
}

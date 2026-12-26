import Testing
@testable import UIKitPrivate

// Which element of an open menu the keys go to.

/// Two rows, a strip of three with its middle one disabled, a disabled row, and a last row.
private let rows = [
    MenuKeyRow(line: 0, middle: 125), MenuKeyRow(line: 1, middle: 125),
    MenuKeyRow(line: 2, middle: 40), MenuKeyRow(line: 2, middle: 125, isEnabled: false), MenuKeyRow(line: 2, middle: 210),
    MenuKeyRow(line: 3, middle: 125, isEnabled: false), MenuKeyRow(line: 4, middle: 125),
]

@Test func menuKeysStartAtAnEnd() {
    #expect(MenuKeys.next(.down, from: nil, among: rows) == 0)
    #expect(MenuKeys.next(.up, from: nil, among: rows) == 6)
    #expect(MenuKeys.next(.right, from: nil, among: rows) == nil)
    #expect(MenuKeys.next(.down, from: nil, among: []) == nil)
}

@Test func menuKeysPassOverWhatIsDisabled() {
    #expect(MenuKeys.next(.down, from: 0, among: rows) == 1)
    #expect(MenuKeys.next(.down, from: 4, among: rows) == 6)
    #expect(MenuKeys.next(.down, from: 6, among: rows) == nil)
    #expect(MenuKeys.next(.up, from: 0, among: rows) == nil)
    #expect(MenuKeys.next(.first, from: 4, among: rows) == 0)
    #expect(MenuKeys.next(.last, from: 0, among: rows) == 6)
}

@Test func menuKeysGoAcrossAStrip() {
    #expect(MenuKeys.next(.right, from: 2, among: rows) == 4)
    #expect(MenuKeys.next(.left, from: 4, among: rows) == 2)
    #expect(MenuKeys.next(.right, from: 4, among: rows) == nil)
    #expect(MenuKeys.next(.right, from: 0, among: rows) == nil)
    var wide = rows
    wide[1].middle = 200
    #expect(MenuKeys.next(.down, from: 1, among: wide) == 4)
}

@Test func menuTypeSelectFollowsTheWord() {
    var typed = MenuTypeSelect()
    let titles: [String?] = ["Copy", "Cut", nil, "Écrire", "Close All"]
    #expect(typed.type("c", at: 1, titles: titles) == 0)
    #expect(typed.type("l", at: 1.5, titles: titles) == 4)
    #expect(typed.isTyping(at: 2.4) && !typed.isTyping(at: 2.6))
    #expect(typed.type("E", at: 5, titles: titles) == 3)
    #expect(typed.type("z", at: 5.1, titles: titles) == nil)
    #expect(typed.text == "Ez")
}

@Test func menuTypeSelectGoesThroughOneLetter() {
    var typed = MenuTypeSelect()
    let titles: [String?] = ["Copy", "Paste", "Cut"]
    #expect(typed.type("c", at: 1, titles: titles) == 0)
    #expect(typed.type("c", at: 1.2, titles: titles, current: 0) == 2)
    #expect(typed.type("c", at: 1.4, titles: titles, current: 2) == 0)
}

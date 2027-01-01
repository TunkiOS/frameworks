import Testing
@testable import UIKitPrivate

extension String: TextUndoContent {
    public var undoLength: Int { utf16.count }
    public func undoAppending(_ other: String) -> String { self + other }
}

@Suite struct TextUndoTests {
    typealias Step = TextUndoStep<String>

    /// Steps recorded one after the other, each taken in by the last when it goes on from it.
    func recorded(_ steps: [(Int, String, String, continues: Bool)]) -> [Step] {
        var result: [Step] = []
        for (location, removed, inserted, continues) in steps {
            let step = Step(location: location, removed: removed, insertedLength: inserted.utf16.count, kind: .typing)
            if !result.isEmpty, result[result.count - 1].absorb(step, continues: continues) { continue }
            result.append(step)
        }
        return result
    }

    /// Takes steps back in a text whose letters are one unit each, and says what is selected then.
    func takingBack(_ steps: [Step], in text: String) -> (String, TextSpan) {
        var letters = Array(text), selection = TextUndoSelection(), selected = TextSpan(location: 0, length: 0)
        for step in steps.reversed() {
            letters.replaceSubrange(step.location..<step.span.end, with: Array(step.removed))
            selected = selection.made(at: step.location, removing: step.insertedLength, inserting: step.removed.count, replacing: step.kind == .replacing)
        }
        return (String(letters), selected)
    }

    @Test func takesTypingBackAtOnce() {
        let steps = recorded("ab c".enumerated().map { ($0.offset, "", String($0.element), true) })
        #expect(steps.count == 1 && steps[0].span == TextSpan(location: 0, length: 4))
        #expect(takingBack(steps, in: "ab c") == ("", TextSpan(location: 0, length: 0)))
    }

    /// Two letters deleted and one typed in "ab c": taking it back selects the two that return.
    @Test func selectsWhatComesBack() {
        let steps = recorded([(3, "c", "", true), (2, " ", "", true), (2, "", "z", true)])
        #expect(steps.count == 1)
        #expect(takingBack(steps, in: "abz") == ("ab c", TextSpan(location: 2, length: 2)))
    }

    /// Letters deleted in place, one behind the other, are changes of their own; the last to come back is selected.
    @Test func keepsSelectionsDeletedApart() {
        let steps = recorded([(1, "b", "", false), (1, "c", "", false)])
        #expect(steps.count == 2)
        #expect(takingBack(steps, in: "a") == ("abc", TextSpan(location: 1, length: 1)))
    }

    /// A letter typed at the end, then one typed over a word at the start: the first change is the last taken back.
    @Test func selectsNothingWhereTheFirstChangeOnlyTyped() {
        let steps = recorded([(11, "", "!", true), (0, "hello", "J", false)])
        #expect(takingBack(steps, in: "J world!") == ("hello world", TextSpan(location: 11, length: 0)))
    }

    /// Deleting what was just typed leaves no trace of it; deleting on takes the letters before.
    @Test func deletesPastWhatWasTyped() {
        let steps = recorded([(3, "", "x", true), (3, "x", "", true), (2, "c", "", true), (2, "", "y", true)])
        #expect(steps.count == 1 && steps[0].removed == "c" && steps[0].span == TextSpan(location: 2, length: 1))
        #expect(takingBack(steps, in: "aby").0 == "abc")
    }

    @Test func startsAnewAwayFromTheEnd() {
        #expect(recorded([(0, "", "ab", true), (1, "", "c", true)]).count == 2)
        #expect(recorded([(0, "", "ab", true), (1, "b", "X", false)]).count == 2)
        #expect(recorded([(0, "", "ab", true), (1, "b", "xy", true)]).count == 1)
        var typed = Step(location: 0, removed: "", insertedLength: 1, kind: .typing)
        let replaced = Step(location: 1, removed: "", insertedLength: 1, kind: .replacing)
        let absorbed = typed.absorb(replaced, continues: true)
        #expect(!absorbed)
    }

    /// Replaced ranges are selected together, wherever each is, and typing among them changes nothing.
    @Test func selectsReplacedRangesTogether() {
        func replaced(_ location: Int, _ removed: String, _ length: Int) -> Step { Step(location: location, removed: removed, insertedLength: length, kind: .replacing) }
        #expect(takingBack([replaced(0, "a", 2), replaced(5, "e", 2)], in: "ZZbcdYYf") == ("abcdef", TextSpan(location: 0, length: 5)))
        #expect(takingBack([replaced(5, "f", 2), replaced(0, "a", 3)], in: "YYYbcdeZZ") == ("abcdef", TextSpan(location: 0, length: 6)))
        #expect(takingBack([replaced(5, "f", 0), replaced(0, "a", 0), replaced(2, "", 1)], in: "bcQde") == ("abcdef", TextSpan(location: 0, length: 6)))
        let typed = Step(location: 3, removed: "", insertedLength: 1, kind: .typing)
        #expect(takingBack([typed, replaced(0, "a", 2)], in: "ZZbcq") == ("abc", TextSpan(location: 0, length: 1)))
    }
}

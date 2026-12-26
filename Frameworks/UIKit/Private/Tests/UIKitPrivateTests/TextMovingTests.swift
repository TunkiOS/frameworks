import Testing
import UIKitPrivate

// What Mac Catalyst 27.0 left of a text view's text after drags of its selection ended.
@Suite struct TextMovingTests {
    private let text = TextEditingState("hello wide world")

    private func rest(_ from: Int, _ to: Int, of text: String = "hello wide world") -> String {
        var state = TextEditingState(text)
        state.replace(state.smartDeletion(of: TextSpan(from: from, to: to)), with: "")
        return state.text(in: TextSpan(location: 0, length: state.units.count))
    }

    @Test func aWordTakesASpaceAlong() {
        #expect(rest(6, 10) == "hello world")
        #expect(rest(0, 5) == "wide world")
        #expect(rest(11, 16) == "hello wide")
    }

    @Test func otherTextIsTakenAsItIs() {
        #expect(rest(7, 9) == "hello we world")
        #expect(rest(0, 16) == "")
        #expect(rest(5, 10) == "hello world")
        #expect(rest(4, 7, of: "one,two,three") == "one,,three")
        #expect(rest(3, 3) == "hello wide world")
    }

    @Test(arguments: [(6, 10, 0, "widehello  world", 0), (6, 10, 16, "hello  worldwide", 12), (6, 10, 2, "hewidello  world", 2),
                      (6, 10, 11, "hello  wideworld", 7), (0, 5, 16, " wide worldhello", 11), (7, 9, 0, "idhello we world", 0)])
    func aMoveSelectsTheTextInItsNewPlace(from: Int, to: Int, position: Int, result: String, place: Int) {
        var state = text
        let moved = state.move(TextSpan(from: from, to: to), to: position)
        #expect(moved)
        #expect(state.text(in: TextSpan(location: 0, length: 16)) == result)
        #expect(state.selection == TextSpan(location: place, length: to - from))
    }

    @Test(arguments: [6, 8, 10]) func aMoveOntoItselfDoesNothing(position: Int) {
        var state = text
        let moved = state.move(TextSpan(from: 6, to: 10), to: position)
        #expect(!moved)
        #expect(state == text)
    }
}

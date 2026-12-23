import Testing
import AppKitPrivate

/// What typed keys do under a table of bindings.
struct KeyBindingInterpreterTests {
    private func own() -> KeyBindingInterpreter {
        KeyBindingInterpreter([
            KeyBindings.Key("^x")!: .following([KeyBindings.Key("a")!: .commands(["one:"]), KeyBindings.Key("b")!: .commands(["two:", "three:"])]),
            KeyBindings.Key("c")!: .commands(["four:"]),
        ])
    }

    @Test func aBindingRunsItsCommands() {
        var keys = own()
        let result = keys.interpret(characters: "c", plain: "c", modifiers: [])
        #expect(result.isBound && result.outputs == [.command("four:")])
    }

    @Test func aPrefixWaitsForTheNextKey() {
        var keys = own()
        let first = keys.interpret(characters: "x", plain: "x", modifiers: .control)
        #expect(first.isBound && first.outputs.isEmpty)
        #expect(keys.interpret(characters: "b", plain: "b", modifiers: []).outputs == [.command("two:"), .command("three:")])
        // The prefix is used up.
        #expect(keys.interpret(characters: "b", plain: "b", modifiers: []).outputs == [.text("b")])
    }

    @Test func aMissAfterAPrefixTypes() {
        var keys = own()
        _ = keys.interpret(characters: "x", plain: "x", modifiers: .control)
        #expect(keys.interpret(characters: "z", plain: "z", modifiers: []).outputs == [.text("z")])
    }

    @Test func unboundCommandKeys() {
        var keys = own(), standard = KeyBindingInterpreter.standard
        #expect(keys.interpret(characters: "q", plain: "q", modifiers: .command).outputs.isEmpty)
        #expect(standard.interpret(characters: "x", plain: "x", modifiers: .command).outputs == [.command(KeyBindings.noCommand)])
    }

    @Test func standardTable() {
        #expect(KeyBindings.standard.count == 230)
        #expect(KeyBindings.commands(characters: "\u{F700}", modifiers: .option) == ["moveBackward:", "moveToBeginningOfParagraph:"])
        #expect(KeyBindings.commands(characters: "\r", modifiers: .shift) == ["insertNewline:"])
    }
}

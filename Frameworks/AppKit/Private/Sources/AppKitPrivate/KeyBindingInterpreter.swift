// Turning keys into commands by a table of bindings, where a key may be the
// start of a longer binding: the keys after it are looked up in its own table.

/// What a key is bound to.
public indirect enum KeyBinding: Equatable, Sendable {
    /// The selectors of commands, run in order.
    case commands([String])
    /// The bindings of the keys that may follow.
    case following([KeyBindings.Key: KeyBinding])
}

/// Reads keys one after another, remembering the start of a longer binding.
public struct KeyBindingInterpreter: Sendable {
    /// What to tell the text being edited.
    public enum Output: Equatable, Sendable {
        case command(String)
        case text(String)
    }

    /// What a key came to.
    public struct Result: Equatable, Sendable {
        /// Whether the key is bound, by itself or as part of a longer binding.
        public var isBound: Bool
        public var outputs: [Output]
    }

    private let bindings: [KeyBindings.Key: KeyBinding]
    private var following: [KeyBindings.Key: KeyBinding]?
    /// The command for a key held with command or control that is not bound, if any.
    private let unbound: String?

    /// An interpreter of the bindings.
    public init(_ bindings: [KeyBindings.Key: KeyBinding], unbound: String? = nil) {
        self.bindings = bindings
        self.unbound = unbound
    }

    /// The standard bindings.
    /// QUIRK: an unbound key held with command or control gives the no-operation
    /// command, which a table of a program's own does not do; observed on macOS
    /// 27.0 with NSKeyBindingManager, pinned by PrivateClassTests.
    public static var standard: KeyBindingInterpreter {
        var bindings: [KeyBindings.Key: KeyBinding] = [:]
        for (key, commands) in KeyBindings.standard { if let key = KeyBindings.Key(key) { bindings[key] = .commands(commands) } }
        return KeyBindingInterpreter(bindings, unbound: KeyBindings.noCommand)
    }

    /// What a key gives. `plain` are its characters without the modifiers but shift.
    /// QUIRK: a key that does not go on with a longer binding types its own
    /// text, and the first key is dropped; observed on macOS 27.0, pinned by PrivateClassTests.
    public mutating func interpret(characters: String, plain: String, modifiers: KeyBindings.Modifiers) -> Result {
        let table = following ?? bindings
        following = nil
        switch KeyBindings.lookups(characters: plain, modifiers: modifiers).lazy.compactMap({ table[$0] }).first {
        case .commands(let commands)?:
            return Result(isBound: true, outputs: commands.map { .command($0) })
        case .following(let next)?:
            following = next
            return Result(isBound: true, outputs: [])
        case nil:
            if let text = KeyBindings.text(characters: characters, modifiers: modifiers) { return Result(isBound: false, outputs: [.text(text)]) }
            return Result(isBound: false, outputs: unbound.map { [.command($0)] } ?? [])
        }
    }
}

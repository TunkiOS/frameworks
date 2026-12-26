/// How the functions of macOS's OpenGL are called elsewhere.
public enum EngineFunctions {
    /// These lose their meaning with the end of their name: they are about programs in assembly language.
    private static let assembly: Set<String> = ["glGetProgramivARB", "glIsProgramARB"]

    /// The names to look for, of which the first that the engine has is used. An extension's function that became part of OpenGL
    /// has lost the end of its name there. Engines have a function for any name one asks for, so that Apple's, which they lack,
    /// come last.
    public static func names(for name: String) -> [String] {
        if assembly.contains(name) { return [name] }
        if name.hasSuffix("APPLE") { return [String(name.dropLast(5)), name] }
        for ending in ["ARB", "EXT", "ATI", "NV"] where name.hasSuffix(ending) { return [name, String(name.dropLast(ending.count))] }
        return [name]
    }
}

/// What a context says of itself, which begins as on macOS: programs read the version from it.
public enum ContextDescription {
    public static func version(isCore: Bool, engine: String) -> String { (isCore ? "4.1 " : "2.1 ") + engine }

    public static func shadingLanguageVersion(isCore: Bool) -> String { isCore ? "4.10" : "1.20" }

    /// The engine's extensions, after those of Apple's that this framework makes of other functions.
    public static func extensions(engine: String) -> String {
        let has = Set(engine.split(separator: " "))
        var added: [String] = []
        func add(_ name: String, over needed: Substring) {
            if has.contains(needed), !has.contains(Substring(name)) { added.append(name) }
        }
        add("GL_APPLE_vertex_array_object", over: "GL_ARB_vertex_array_object")
        if !has.contains("GL_APPLE_fence") { added.append("GL_APPLE_fence") }
        return (added + (engine.isEmpty ? [] : [engine])).joined(separator: " ")
    }

    /// The most that a Mac says of texture units, or nil for what isn't about them. Programs keep that many in arrays.
    public static func limit(of name: UInt32, isCore: Bool) -> Int32? {
        switch name {
        case 0x8872, 0x8B4C: 16
        case 0x8B4D: isCore ? 80 : 16
        case 0x8871, 0x84E2: 8
        case 0x821B: isCore ? 4 : nil                      // the version, which is 4.1 at most
        case 0x821C: isCore ? 1 : nil
        default: nil
        }
    }
}

/// Programs in assembly language (ARB_vertex_program and ARB_fragment_program).
public enum AssemblyProgram {
    /// The text as the published grammar has it: lines end with a line feed, and an `ALIAS` of an attribute, a result or a
    /// parameter, which macOS takes, becomes the declaration for it. Nil if nothing needs a change.
    public static func fitted(_ text: String) -> String? {
        let lines = text.replacing("\r\n", with: "\n").replacing("\r", with: "\n")
        var out = ""
        var rest = lines[...]
        while let start = rest.firstRange(of: "ALIAS") {
            out += rest[..<start.lowerBound]
            rest = rest[start.upperBound...]
            let statement = rest.prefix { $0 != ";" && $0 != "\n" }
            let source = statement.split(separator: "=", maxSplits: 1).dropFirst().first?.drop { $0 == " " || $0 == "\t" } ?? ""
            out += source.hasPrefix("result.") ? "OUTPUT"
                : source.hasPrefix("vertex.") || source.hasPrefix("fragment.") ? "ATTRIB"
                : source.hasPrefix("program.") || source.hasPrefix("state.") ? "PARAM" : "ALIAS"
        }
        out += rest
        return out == text ? nil : out
    }
}

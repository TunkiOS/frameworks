/// How the functions of iOS's OpenGL ES are called elsewhere.
public enum EngineFunctions {
    /// The names to look for, of which the first that the engine has is used. An extension's function that became part of
    /// OpenGL ES 3 has lost the end of its name there.
    public static func names(for name: String) -> [String] {
        if name == "glDiscardFramebufferEXT" { return [name, "glInvalidateFramebuffer"] }
        for ending in ["OES", "EXT", "APPLE"] where name.hasSuffix(ending) { return [name, String(name.dropLast(ending.count))] }
        return [name]
    }
}

/// What a context says of itself, which begins as on iOS: programs read the version from it.
public enum ContextDescription {
    public static func version(api: Int, engine: String) -> String {
        "OpenGL ES" + (api == 1 ? "-CM 1.1" : api == 3 ? " 3.0" : " 2.0") + " (" + engine + ")"
    }

    /// Nil for OpenGL ES 1, which has no shaders.
    public static func shadingLanguageVersion(api: Int) -> String? {
        api == 1 ? nil : "OpenGL ES GLSL ES " + (api == 3 ? "3.00" : "1.00")
    }

    /// The engine's extensions, after those that this framework adds. Those come first: old programs read only the beginning.
    public static func extensions(adding added: [String], to engine: String) -> String {
        let has = Set(engine.split(separator: " ").map(String.init))
        return (added.filter { !has.contains($0) } + (engine.isEmpty ? [] : [engine])).joined(separator: " ")
    }
}

/// When a frame is shown.
public enum FramePace {
    /// How long to wait before a frame, so that programs that draw one after another don't run faster than a display, and the time
    /// that counts as the frame's. Frames that come about as fast as the display's aren't held up.
    public static func wait(now: Double, last: Double, framesPerSecond: Double = 60) -> (seconds: Double, shown: Double) {
        let due = last + 1 / framesPerSecond - 0.0005
        guard due > now, last <= now else { return (0, now) }
        return (due - now, due)
    }
}

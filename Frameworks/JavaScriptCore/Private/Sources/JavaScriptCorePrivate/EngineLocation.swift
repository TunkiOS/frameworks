/// Where the engine that runs JavaScript is.
public enum EngineLocation {
    /// The variable that names the engine's library.
    public static let variable = "JAVASCRIPTCORE_ENGINE_LIBRARY"

    /// The paths to try, in order: the library that is named, or the one in the folder of this framework.
    public static func candidates(environment: [String: String], framework: String?) -> [String] {
        if let named = environment[variable], !named.isEmpty { return [named] }
        return framework.map { [$0 + "/Libraries/libJavaScriptCoreEngine.dylib"] } ?? []
    }
}

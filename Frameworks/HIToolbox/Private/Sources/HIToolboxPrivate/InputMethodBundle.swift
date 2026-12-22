/// What an input method bundle's information property list says about the
/// sources it provides, read by the caller into plain values.
public struct InputMethodBundleInfo: Sendable, Hashable {
    /// One input mode the bundle lists.
    public struct Mode: Sendable, Hashable {
        /// The mode's usage class, the key it is listed under.
        public var inputModeIdentifier: String
        /// The source identifier the mode names for itself, if any.
        public var sourceIdentifier: String?
        /// The language the mode is meant for, if any.
        public var intendedLanguage: String?

        /// Describes a mode.
        public init(inputModeIdentifier: String, sourceIdentifier: String? = nil, intendedLanguage: String? = nil) {
            self.inputModeIdentifier = inputModeIdentifier
            self.sourceIdentifier = sourceIdentifier
            self.intendedLanguage = intendedLanguage
        }
    }

    /// The bundle identifier.
    public var bundleIdentifier: String
    /// The source identifier the bundle names for itself, if any.
    public var sourceIdentifier: String?
    /// The language the input method is meant for, if any.
    public var intendedLanguage: String?
    /// The name to show, if the bundle has one.
    public var name: String?
    /// The input modes, in a stable order.
    public var modes: [Mode]

    /// Describes a bundle.
    public init(bundleIdentifier: String, sourceIdentifier: String? = nil, intendedLanguage: String? = nil,
                name: String? = nil, modes: [Mode] = []) {
        self.bundleIdentifier = bundleIdentifier
        self.sourceIdentifier = sourceIdentifier
        self.intendedLanguage = intendedLanguage
        self.name = name
        self.modes = modes
    }

    /// The sources the bundle provides: the input method, then its modes. An
    /// input method with modes is selected through them, never itself. A source
    /// with no identifier of its own takes the bundle identifier; a mode takes
    /// the bundle identifier followed by its usage class, less any leading part
    /// that repeats the bundle identifier or ends in ".inputmethod.".
    public var descriptors: [InputSourceDescriptor] {
        let methodIdentifier = sourceIdentifier ?? bundleIdentifier
        let languages = intendedLanguage.map { [$0] } ?? []
        let method = InputSourceDescriptor(
            identifier: methodIdentifier,
            kind: modes.isEmpty ? .inputMethodWithoutModes : .inputMethodWithModes,
            localizedName: name ?? methodIdentifier,
            languages: languages,
            bundleIdentifier: bundleIdentifier,
            isSelectCapable: modes.isEmpty
        )
        let modeSources = modes.map { mode in
            InputSourceDescriptor(
                identifier: mode.sourceIdentifier ?? Self.modeIdentifier(bundle: bundleIdentifier, usage: mode.inputModeIdentifier),
                kind: .inputMode,
                localizedName: mode.inputModeIdentifier,
                languages: mode.intendedLanguage.map { [$0] } ?? languages,
                bundleIdentifier: bundleIdentifier,
                inputModeIdentifier: mode.inputModeIdentifier,
                parentIdentifier: methodIdentifier
            )
        }
        return [method] + modeSources
    }

    static func modeIdentifier(bundle: String, usage: String) -> String {
        var suffix = Substring(usage)
        if suffix.hasPrefix(bundle + ".") {
            suffix = suffix.dropFirst(bundle.count + 1)
        } else if let range = suffix.range(of: ".inputmethod.") {
            suffix = suffix[range.upperBound...]
        }
        return bundle + "." + suffix
    }
}

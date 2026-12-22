import Synchronization

/// Why an input source request was refused: the Mac OS `paramErr`.
public struct InputSourceError: Error, Equatable, Sendable {
    /// The status code programs see.
    public let status: Int32

    /// The request named no usable source, or one in the wrong state.
    public static let parameter = InputSourceError(status: -50)
}

/// The installed input sources, which are enabled, which are selected, the
/// order keyboard sources were last used in, and the keyboard layout overrides
/// input methods have set.
public final class InputSourceRegistry: Sendable {
    private struct State {
        var installed: [InputSourceDescriptor]
        var enabled: Set<String>
        var selectedKeyboard: String
        var selectedOthers: Set<String> = []
        /// Keyboard sources, most recently selected first.
        var recent: [String]
        /// Keyboard layout overrides, by the input method or mode that set them.
        var overrides: [String: String] = [:]

        func descriptor(_ identifier: String) -> InputSourceDescriptor? {
            installed.first { $0.identifier == identifier }
        }

        /// Enabled, and for an input mode also its input method: the sources a
        /// user could pick now.
        func isAvailable(_ source: InputSourceDescriptor) -> Bool {
            guard enabled.contains(source.identifier) else { return false }
            guard source.kind == .inputMode, let parent = source.parentIdentifier else { return true }
            return enabled.contains(parent)
        }

        func isSelected(_ identifier: String) -> Bool {
            identifier == selectedKeyboard || selectedOthers.contains(identifier)
        }

        /// The default ASCII-capable keyboard layout: the first one installed.
        var defaultLayout: InputSourceDescriptor? {
            installed.first { $0.kind == .keyboardLayout && $0.isASCIICapable }
        }

        func mostRecent(where condition: (InputSourceDescriptor) -> Bool) -> InputSourceDescriptor? {
            for identifier in recent {
                if let source = descriptor(identifier), condition(source) { return source }
            }
            return nil
        }

        mutating func select(keyboard identifier: String) {
            guard identifier != selectedKeyboard else { return }
            overrides[selectedKeyboard] = nil
            selectedKeyboard = identifier
            recent.removeAll { $0 == identifier }
            recent.insert(identifier, at: 0)
        }

        /// Moves the keyboard selection away from a source that stopped being
        /// available, to the most recent keyboard source still available.
        mutating func reselectKeyboard() throws(InputSourceError) {
            guard let current = descriptor(selectedKeyboard), !isAvailable(current) else { return }
            let replacement = mostRecent { $0.identifier != current.identifier && isAvailable($0) && $0.isSelectCapable }
                ?? installed.first { $0.category == .keyboard && $0.isSelectCapable && isAvailable($0) }
            guard let replacement else { throw .parameter }
            select(keyboard: replacement.identifier)
        }
    }

    private let state: Mutex<State>

    /// A registry of the given sources, with those listed enabled and one
    /// keyboard source selected.
    public init(installed: [InputSourceDescriptor], enabled: Set<String>, selected: String) {
        precondition(installed.contains { $0.identifier == selected && $0.category == .keyboard },
                     "The selected source must be an installed keyboard source")
        state = Mutex(State(installed: installed, enabled: enabled.union([selected]),
                            selectedKeyboard: selected, recent: [selected]))
    }

    /// The process's registry: the U.S. keyboard layout, enabled and selected.
    public static let shared = InputSourceRegistry(installed: [.usKeyboardLayout],
                                                   enabled: [InputSourceDescriptor.usKeyboardLayout.identifier],
                                                   selected: InputSourceDescriptor.usKeyboardLayout.identifier)

    /// Every installed source, in installation order.
    public var installed: [InputSourceDescriptor] { state.withLock { $0.installed } }

    /// The installed source with the identifier.
    public func descriptor(_ identifier: String) -> InputSourceDescriptor? {
        state.withLock { $0.descriptor(identifier) }
    }

    /// Whether the source is enabled.
    public func isEnabled(_ identifier: String) -> Bool { state.withLock { $0.enabled.contains(identifier) } }

    /// Whether the source is selected.
    public func isSelected(_ identifier: String) -> Bool { state.withLock { $0.isSelected(identifier) } }

    /// A property of a source, or nil when the source lacks it.
    public func value(_ property: InputSourceProperty, of identifier: String) -> InputSourceValue? {
        state.withLock { state in
            guard let source = state.descriptor(identifier) else { return nil }
            switch property {
            case .category: return .string(source.category.rawValue)
            case .kind: return .string(source.kind.rawValue)
            case .isASCIICapable: return .boolean(source.isASCIICapable)
            case .isEnableCapable: return .boolean(source.isEnableCapable)
            case .isSelectCapable: return .boolean(source.isSelectCapable)
            case .isEnabled: return .boolean(state.enabled.contains(identifier))
            case .isSelected: return .boolean(state.isSelected(identifier))
            case .identifier: return .string(source.identifier)
            case .bundleIdentifier: return source.bundleIdentifier.map(InputSourceValue.string)
            case .inputModeIdentifier: return source.inputModeIdentifier.map(InputSourceValue.string)
            case .localizedName: return .string(source.localizedName)
            case .languages: return .strings(source.languages)
            case .unicodeKeyLayoutData: return source.unicodeLayout.map(InputSourceValue.data)
            case .icon, .iconImageURL: return nil
            }
        }
    }

    /// The sources whose properties equal every entry of the filter, keyed by
    /// the property keys' string values. Only sources a user could pick now
    /// are included unless `includeAllInstalled` is set. A key that is not a
    /// property matches nothing; keys a filter may not name are skipped.
    public func sources(matching filter: [String: InputSourceValue]?, includeAllInstalled: Bool) -> [InputSourceDescriptor] {
        let candidates = state.withLock { state in
            state.installed.filter { includeAllInstalled || state.isAvailable($0) }
        }
        guard let filter else { return candidates }
        var conditions: [(InputSourceProperty, InputSourceValue)] = []
        for (key, value) in filter {
            guard let property = InputSourceProperty(rawValue: key) else { return [] }
            if property.filters { conditions.append((property, value)) }
        }
        return candidates.filter { source in
            conditions.allSatisfy { value($0.0, of: source.identifier) == $0.1 }
        }
    }

    /// The enabled ASCII-capable keyboard sources a user could pick now.
    public var asciiCapableKeyboardSources: [InputSourceDescriptor] {
        state.withLock { state in
            state.installed.filter { $0.category == .keyboard && $0.isASCIICapable && state.isAvailable($0) }
        }
    }

    /// The selected keyboard source.
    public var currentKeyboardSource: InputSourceDescriptor {
        state.withLock { $0.descriptor($0.selectedKeyboard)! }
    }

    /// The keyboard layout typing goes through now: the selected source when
    /// it is a layout, else the selected input method's override, else the
    /// most recently used ASCII-capable layout.
    public var currentKeyboardLayout: InputSourceDescriptor? {
        state.withLock { state in
            let current = state.descriptor(state.selectedKeyboard)!
            if current.kind == .keyboardLayout { return current }
            if let override = state.overrides[current.identifier], let layout = state.descriptor(override) { return layout }
            return state.mostRecent { $0.kind == .keyboardLayout && $0.isASCIICapable } ?? state.defaultLayout
        }
    }

    /// The most recently used ASCII-capable keyboard source, or the default
    /// ASCII-capable layout when none has been used.
    public var currentASCIICapableKeyboardSource: InputSourceDescriptor? {
        state.withLock { state in
            state.mostRecent { $0.category == .keyboard && $0.isASCIICapable } ?? state.defaultLayout
        }
    }

    /// The most recently used ASCII-capable keyboard layout, or the default
    /// one when none has been used.
    public var currentASCIICapableKeyboardLayout: InputSourceDescriptor? {
        state.withLock { state in
            state.mostRecent { $0.kind == .keyboardLayout && $0.isASCIICapable } ?? state.defaultLayout
        }
    }

    /// The source to type a language with: one a user could pick now that
    /// lists the language (or, failing that, its base language), preferring
    /// the most recently used, then one intended for it. A tag no installed
    /// source lists gets the current ASCII-capable keyboard source; one that
    /// only sources a user cannot pick now list gets nil, and so does an empty
    /// tag.
    // QUIRK: a language no installed source lists gets the U.S. layout, the
    // current ASCII-capable source, while one listed only by disabled sources
    // ("ja", "cs-CZ") gets NULL; matching ignores case and "_" versus "-".
    // Observed with TISCopyInputSourceForLanguage on macOS 27.0, pinned by
    // inputSourceForLanguageFallsBackOnlyForUnlistedLanguages.
    public func source(forLanguage tag: String) -> InputSourceDescriptor? {
        let wanted = Self.canonical(tag)
        guard !wanted.isEmpty else { return nil }
        let base = wanted.split(separator: "-").first.map(String.init) ?? wanted
        return state.withLock { state -> InputSourceDescriptor? in
            func lists(_ source: InputSourceDescriptor, _ language: String) -> Bool {
                source.languages.contains { Self.canonical($0) == language }
            }
            func listsBase(_ source: InputSourceDescriptor) -> Bool {
                source.languages.contains { Self.canonical($0).split(separator: "-").first.map(String.init) == base }
            }
            let keyboards = state.installed.filter { $0.category == .keyboard && $0.isSelectCapable }
            for match in [{ lists($0, wanted) }, listsBase] as [(InputSourceDescriptor) -> Bool] {
                let listing = keyboards.filter(match)
                guard !listing.isEmpty else { continue }
                let available = listing.filter { state.isAvailable($0) }
                if let recent = state.mostRecent(where: { source in available.contains(source) }) { return recent }
                return available.first { source in source.languages.first.map { Self.canonical($0) == wanted } ?? false }
                    ?? available.first
            }
            return state.mostRecent { $0.category == .keyboard && $0.isASCIICapable } ?? state.defaultLayout
        }
    }

    private static func canonical(_ tag: String) -> String {
        String(tag.lowercased().map { $0 == "_" ? "-" : $0 })
    }

    /// Selects a source. A keyboard source replaces the selected one; a
    /// palette or ink source is selected beside it.
    // QUIRK: a source that can never be enabled (an input method's private
    // layout) is accepted with no effect rather than refused. Observed with
    // TISSelectInputSource on com.apple.keylayout.GJCRomaja on macOS 27.0,
    // pinned by sourcesThatCannotBeEnabledIgnoreRequests.
    public func select(_ identifier: String) throws(InputSourceError) {
        try state.withLock { (state: inout State) throws(InputSourceError) in
            guard let source = state.descriptor(identifier) else { throw .parameter }
            guard source.isEnableCapable else { return }
            guard source.isSelectCapable, state.isAvailable(source) else { throw .parameter }
            if source.category == .keyboard {
                state.select(keyboard: identifier)
            } else {
                state.selectedOthers.insert(identifier)
            }
        }
    }

    /// Deselects a palette or ink source. Keyboard sources are deselected only
    /// by selecting another, so asking for one is refused.
    public func deselect(_ identifier: String) throws(InputSourceError) {
        try state.withLock { (state: inout State) throws(InputSourceError) in
            guard let source = state.descriptor(identifier), source.category != .keyboard else { throw .parameter }
            state.selectedOthers.remove(identifier)
        }
    }

    /// Enables a source. An input mode needs its input method enabled first.
    public func enable(_ identifier: String) throws(InputSourceError) {
        try state.withLock { (state: inout State) throws(InputSourceError) in
            guard let source = state.descriptor(identifier) else { throw .parameter }
            guard source.isEnableCapable else { return }
            if source.kind == .inputMode, let parent = source.parentIdentifier, !state.enabled.contains(parent) {
                throw .parameter
            }
            state.enabled.insert(identifier)
        }
    }

    /// Disables a source, which also deselects it. When it was the selected
    /// keyboard source, or the input method of the selected mode, the most
    /// recently used keyboard source still available is selected instead;
    /// with none left the request is refused and nothing changes.
    public func disable(_ identifier: String) throws(InputSourceError) {
        try state.withLock { (state: inout State) throws(InputSourceError) in
            guard let source = state.descriptor(identifier) else { throw .parameter }
            guard source.isEnableCapable, state.enabled.contains(identifier) else { return }
            var changed = state
            changed.enabled.remove(identifier)
            changed.selectedOthers.remove(identifier)
            try changed.reselectKeyboard()
            state = changed
        }
    }

    /// Sets the keyboard layout the selected input method types through.
    // QUIRK: when the selected keyboard source is not an input method the
    // call succeeds with no effect, though a layout is still required.
    // Observed with TISSetInputMethodKeyboardLayoutOverride while the U.S.
    // layout was selected on macOS 27.0, pinned by
    // overrideNeedsALayoutAndAnInputMethod.
    public func setKeyboardLayoutOverride(_ identifier: String) throws(InputSourceError) {
        try state.withLock { (state: inout State) throws(InputSourceError) in
            guard let layout = state.descriptor(identifier), layout.kind == .keyboardLayout else { throw .parameter }
            let current = state.descriptor(state.selectedKeyboard)!
            guard current.kind.isInputMethod else { return }
            state.overrides[current.identifier] = identifier
        }
    }

    /// The selected input method's keyboard layout override, if it set one.
    public var keyboardLayoutOverride: InputSourceDescriptor? {
        state.withLock { state in
            state.overrides[state.selectedKeyboard].flatMap { state.descriptor($0) }
        }
    }

    /// Installs sources, disabled. A source whose identifier is already
    /// installed is left as it was. Returns the sources added.
    @discardableResult
    public func install(_ sources: [InputSourceDescriptor]) -> [InputSourceDescriptor] {
        state.withLock { state in
            var added: [InputSourceDescriptor] = []
            for source in sources where state.descriptor(source.identifier) == nil {
                state.installed.append(source)
                added.append(source)
            }
            return added
        }
    }
}

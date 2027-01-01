import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// The files and fonts a program registers, for as long as it runs: the only scope there is here.
private enum FontRegistry {
    typealias Handler = @convention(block) (OpaquePointer, Bool) -> Bool

    static func error(_ code: CTFontManagerError, _ urls: [URL], underlying: (any Error)? = nil) -> NSError {
        var information: [String: Any] = [kCTFontManagerErrorFontURLsKey as String: urls, NSLocalizedFailureReasonErrorKey: reason(code)]
        information[NSLocalizedDescriptionKey] = "The fonts couldn't be registered or unregistered. \(reason(code))"
        information[NSUnderlyingErrorKey] = underlying
        return NSError(domain: kCTFontManagerErrorDomain as String, code: code.rawValue, userInfo: information)
    }

    private static func reason(_ code: CTFontManagerError) -> String {
        switch code {
        case .fileNotFound: "There is no such file."
        case .unrecognizedFormat: "The file isn't a font."
        case .alreadyRegistered: "The file is registered already."
        case .notRegistered: "The file isn't registered."
        case .unsupportedScope: "Fonts can be registered only for the program."
        default: "Something is missing or isn't allowed."
        }
    }

    /// Registers files or takes them away, and gives what went wrong.
    static func set(_ urls: [URL], isRegistered: Bool, scope: UInt32) -> [NSError] {
        switch scope {
        case CTFontManagerScope.process.rawValue: break
        // QUIRK: no scope is a wrong parameter. Observed on macOS 27.0.1; checkRegistering pins it.
        case CTFontManagerScope.none.rawValue: return [NSError(domain: NSOSStatusErrorDomain, code: -50)]
        default: return [error(.unsupportedScope, urls)]
        }
        // QUIRK: files that aren't registered are in one error together, and others that failed in one each.
        // Observed on macOS 27.0.1 with two missing files and one registered twice; checkRegistering pins it.
        var errors: [NSError] = [], unregistered: [URL] = [], isChanged = false
        for url in urls {
            do throws(FontCatalog.RegistrationError) {
                if isRegistered { try FontCatalog.shared.register(path: url.path) } else { try FontCatalog.shared.unregister(path: url.path) }
                isChanged = true
            } catch {
                switch error {
                case .fileNotFound: errors.append(self.error(.fileNotFound, [url], underlying: NSError(domain: NSPOSIXErrorDomain, code: Int(ENOENT))))
                case .unrecognizedFormat: errors.append(self.error(.unrecognizedFormat, [url]))
                case .alreadyRegistered: errors.append(self.error(.alreadyRegistered, [url]))
                case .notRegistered: unregistered.append(url)
                }
            }
        }
        if !unregistered.isEmpty { errors.append(error(.notRegistered, unregistered)) }
        if isChanged { changed() }
        return errors
    }

    /// Tells the program its fonts aren't what they were, once it is back in its run loop.
    static func changed() {
        DispatchQueue.main.async { NotificationCenter.default.post(name: Notification.Name(kCTFontManagerRegisteredFontsChangedNotification as String), object: nil) }
    }

    /// Does some of the files' registrations, and gives a program's block the errors at once.
    static func set(_ urls: [URL], isRegistered: Bool, scope: UInt32, _ handler: Handler?) {
        // QUIRK: no files at all are a wrong argument. Observed on macOS 27.0.1; checkRegistering pins it.
        finish(handler, urls.isEmpty ? [NSError(domain: NSPOSIXErrorDomain, code: Int(EINVAL))] : set(urls, isRegistered: isRegistered, scope: scope))
    }

    static func finish(_ handler: Handler?, _ errors: [NSError]) {
        guard let handler else { return }
        let errors = errors as NSArray
        withExtendedLifetime(errors) { _ = handler(unretained(errors)!, true) }
    }

    /// The files some descriptors' fonts are in, each once, and the descriptors of no file.
    static func files(of descriptors: [NativeFontDescriptor]) -> (urls: [URL], missing: [NativeFontDescriptor]) {
        var urls: [URL] = [], missing: [NativeFontDescriptor] = []
        for descriptor in descriptors {
            guard let path = descriptor.location?.path ?? (descriptor[kCTFontURLAttribute] as? URL)?.path ?? descriptor.registrable?.location.path else {
                missing.append(descriptor)
                continue
            }
            let url = URL(fileURLWithPath: path)
            if !urls.contains(url) { urls.append(url) }
        }
        return (urls, missing)
    }

    static func setEnabled(_ descriptors: [NativeFontDescriptor], _ isEnabled: Bool) {
        for name in descriptors.compactMap({ $0.registrable?.name }) { FontCatalog.shared.setEnabled(name, isEnabled) }
        NativeFontDescriptor.forgetMatches()
    }

    static func set(_ descriptors: OpaquePointer?, isRegistered: Bool, scope: UInt32, isEnabled: Bool, _ handler: Handler?) {
        let descriptors = (object(descriptors, as: NSArray.self) ?? []).compactMap { NativeFontDescriptor.of($0) }, files = files(of: descriptors)
        var errors = files.missing.isEmpty ? [] : [NSError(domain: kCTFontManagerErrorDomain as String, code: CTFontManagerError.insufficientInfo.rawValue,
                                                           userInfo: ["CTFontManagerErrorFontDescriptors": bridged(files.missing)])]
        if !files.urls.isEmpty { errors += set(files.urls, isRegistered: isRegistered, scope: scope) }
        if !isEnabled { setEnabled(descriptors, false) }
        finish(handler, errors)
    }
}

private extension NativeFontDescriptor {
    /// The face it is for and no other, if there is one.
    var registrable: Typeface? {
        if let location { return Typeface.open(location) }
        return (self[kCTFontNameAttribute] as? String).flatMap(FontCatalog.shared.typeface(named:))
    }

    static func of(_ faces: [Typeface]) -> [NativeFontDescriptor] { faces.flatMap(FontCatalog.entries).map { NativeFontDescriptor($0) } }
}

private func files(_ array: OpaquePointer?) -> [URL] { (object(array, as: NSArray.self) ?? []).compactMap { $0 as? URL } }
private func file(_ reference: OpaquePointer?) -> URL? { object(reference, as: NSURL.self).map { $0 as URL } }

// MARK: The fonts there are

private var visible: [FontCatalog.Entry] { FontCatalog.shared.entries.filter { !$0.isHidden && FontCatalog.shared.isEnabled($0.name) } }

/// The names of the fonts there are.
@c(CTFontManagerCopyAvailablePostScriptNames)
public func availableFontNames() -> OpaquePointer? { retained(visible.map(\.name) as NSArray) }

/// The families of the fonts there are, by letters whatever their case.
@c(CTFontManagerCopyAvailableFontFamilyNames)
public func availableFamilies() -> OpaquePointer? {
    retained(Set(visible.map(\.family)).sorted { ($0.lowercased(), $0) < ($1.lowercased(), $1) } as NSArray)
}

// MARK: Fonts of files and data

/// The descriptors of the fonts in a file, which needn't be registered; none if it has none.
///
/// QUIRK: a variable font has one for each style it names, in its order. Observed on macOS 27.0.1 with five fonts;
/// checkNamedStyles pins it.
@c(CTFontManagerCreateFontDescriptorsFromURL)
public func fontDescriptors(url: OpaquePointer?) -> OpaquePointer? {
    guard let path = file(url)?.path, case let faces = Typeface.faces(.file(path)), !faces.isEmpty else { return nil }
    return retained(bridged(NativeFontDescriptor.of(faces)))
}

/// The descriptor of the first font in some data.
@c(CTFontManagerCreateFontDescriptorFromData)
public func fontDescriptor(data: OpaquePointer?) -> OpaquePointer? {
    object(data, as: NSData.self).flatMap { Typeface.faces(data: $0 as Data).first }.map { NativeFontDescriptor(FontCatalog.entry($0)) }.flatMap { retained($0) }
}

/// The descriptors of the fonts in some data, which may be of none. They are as those of a file.
@c(CTFontManagerCreateFontDescriptorsFromData)
public func fontDescriptors(data: OpaquePointer?) -> OpaquePointer? {
    retained(bridged(NativeFontDescriptor.of(object(data, as: NSData.self).map { Typeface.faces(data: $0 as Data) } ?? [])))
}

// MARK: Registering

private func set(_ url: OpaquePointer?, isRegistered: Bool, _ scope: UInt32, _ error: UnsafeMutablePointer<OpaquePointer?>?) -> Bool {
    guard let url = file(url) else { return false }
    guard let failure = FontRegistry.set([url], isRegistered: isRegistered, scope: scope).first else { return true }
    error?.pointee = retained(failure)
    return false
}

private func set(_ urls: OpaquePointer?, isRegistered: Bool, _ scope: UInt32, errors: UnsafeMutablePointer<OpaquePointer?>?) -> Bool {
    let failures = FontRegistry.set(files(urls), isRegistered: isRegistered, scope: scope)
    if !failures.isEmpty { errors?.pointee = retained(failures as NSArray) }
    return failures.isEmpty
}

/// Makes a file's fonts available to the program.
@c(CTFontManagerRegisterFontsForURL)
public func registerFonts(_ url: OpaquePointer?, _ scope: UInt32, _ error: UnsafeMutablePointer<OpaquePointer?>?) -> Bool { set(url, isRegistered: true, scope, error) }

/// Takes a file's fonts away.
@c(CTFontManagerUnregisterFontsForURL)
public func unregisterFonts(_ url: OpaquePointer?, _ scope: UInt32, _ error: UnsafeMutablePointer<OpaquePointer?>?) -> Bool { set(url, isRegistered: false, scope, error) }

/// Makes several files' fonts available to the program.
@c(CTFontManagerRegisterFontsForURLs)
public func registerFonts(_ urls: OpaquePointer?, _ scope: UInt32, errors: UnsafeMutablePointer<OpaquePointer?>?) -> Bool { set(urls, isRegistered: true, scope, errors: errors) }

/// Takes several files' fonts away.
@c(CTFontManagerUnregisterFontsForURLs)
public func unregisterFonts(_ urls: OpaquePointer?, _ scope: UInt32, errors: UnsafeMutablePointer<OpaquePointer?>?) -> Bool { set(urls, isRegistered: false, scope, errors: errors) }

/// Makes several files' fonts available, to be found by asking or by their names alone, and gives a block the errors.
@c(CTFontManagerRegisterFontURLs)
public func registerFonts(_ urls: OpaquePointer?, _ scope: UInt32, _ isEnabled: Bool, _ handler: (@convention(block) (OpaquePointer, Bool) -> Bool)?) {
    let files = files(urls)
    FontRegistry.set(files, isRegistered: true, scope: scope, handler)
    if !isEnabled { FontRegistry.setEnabled(files.flatMap { NativeFontDescriptor.of(Typeface.faces(.file($0.path))) }, false) }
}

/// Takes several files' fonts away, and gives a block the errors.
@c(CTFontManagerUnregisterFontURLs)
public func unregisterFonts(_ urls: OpaquePointer?, _ scope: UInt32, _ handler: (@convention(block) (OpaquePointer, Bool) -> Bool)?) {
    FontRegistry.set(files(urls), isRegistered: false, scope: scope, handler)
}

/// Makes the files of some descriptors' fonts available, and gives a block the errors.
@c(CTFontManagerRegisterFontDescriptors)
public func registerDescriptors(_ descriptors: OpaquePointer?, _ scope: UInt32, _ isEnabled: Bool, _ handler: (@convention(block) (OpaquePointer, Bool) -> Bool)?) {
    FontRegistry.set(descriptors, isRegistered: true, scope: scope, isEnabled: isEnabled, handler)
}

/// Takes the files of some descriptors' fonts away, and gives a block the errors.
@c(CTFontManagerUnregisterFontDescriptors)
public func unregisterDescriptors(_ descriptors: OpaquePointer?, _ scope: UInt32, _ handler: (@convention(block) (OpaquePointer, Bool) -> Bool)?) {
    FontRegistry.set(descriptors, isRegistered: false, scope: scope, isEnabled: true, handler)
}

/// Makes a graphics font available to the program. One that is available already may be registered again.
@c(CTFontManagerRegisterGraphicsFont)
public func registerFont(graphicsFont: OpaquePointer?, _ error: UnsafeMutablePointer<OpaquePointer?>?) -> Bool {
    guard let font: CGFont = object(graphicsFont) else { return false }
    guard let face = Typeface.of(font) else {
        error?.pointee = retained(NSError(domain: kCTFontManagerErrorDomain as String, code: CTFontManagerError.invalidFontData.rawValue))
        return false
    }
    FontCatalog.shared.register(face)
    FontRegistry.changed()
    return true
}

/// Takes a graphics font away.
@c(CTFontManagerUnregisterGraphicsFont)
public func unregisterFont(graphicsFont: OpaquePointer?, _ error: UnsafeMutablePointer<OpaquePointer?>?) -> Bool {
    guard let font: CGFont = object(graphicsFont) else { return false }
    guard let face = Typeface.of(font), (try? FontCatalog.shared.unregister(face)) != nil else {
        // QUIRK: the error's code is none of those there are names for. Observed on macOS 27.0.1; checkRegistering pins it.
        error?.pointee = retained(NSError(domain: kCTFontManagerErrorDomain as String, code: -1))
        return false
    }
    FontRegistry.changed()
    return true
}

/// Orders families' names as a menu has them: by letters whatever their case, and numbers by their values.
@c(CTFontManagerCompareFontFamilyNames)
public func compareFamilies(_ first: OpaquePointer?, _ second: OpaquePointer?, _ context: UnsafeMutableRawPointer?) -> Int {
    guard let first = string(first), let second = string(second) else { return 0 }
    return first.compare(second, options: [.caseInsensitive, .numeric], locale: .current).rawValue
}

#if os(macOS)
/// The files of the fonts there are: a URL for each font, which has its name.
@c(CTFontManagerCopyAvailableFontURLs)
public func availableFontURLs() -> OpaquePointer? {
    retained(visible.compactMap { entry -> URL? in
        guard let path = entry.location.path, var parts = URLComponents(url: URL(fileURLWithPath: path), resolvingAgainstBaseURL: true) else { return nil }
        // QUIRK: the name is the fragment. Observed on macOS 27.0.1; checkManager pins it.
        parts.fragment = "postscript-name=\(entry.name)"
        return parts.url
    } as NSArray)
}

/// Whether a file has a font.
@c(CTFontManagerIsSupportedFont)
public func isFontFile(_ url: OpaquePointer?) -> Bool { file(url).map { !Typeface.faces(.file($0.path)).isEmpty } ?? false }

/// Where a file's fonts are available: to the program that registered it, or to all as the system's are.
@c(CTFontManagerGetScopeForURL)
public func fontScope(_ url: OpaquePointer?) -> UInt32 {
    guard let path = file(url)?.path else { return CTFontManagerScope.none.rawValue }
    if FontCatalog.shared.registeredPaths.contains(path) { return CTFontManagerScope.process.rawValue }
    return (FontCatalog.shared.entries.contains { $0.location.path == path } ? CTFontManagerScope.persistent : .none).rawValue
}

/// Lets fonts be found by asking or by their names alone, in this program.
@c(CTFontManagerEnableFontDescriptors)
public func enableFonts(_ descriptors: OpaquePointer?, _ isEnabled: Bool) {
    FontRegistry.setEnabled((object(descriptors, as: NSArray.self) ?? []).compactMap { NativeFontDescriptor.of($0) }.flatMap { $0.matches() }, isEnabled)
    FontRegistry.changed()
}

/// A source that never asks for fonts, as no program asks another for them here.
@c(CTFontManagerCreateFontRequestRunLoopSource)
public func fontRequestSource(_ order: Int, _ matches: (@convention(block) (OpaquePointer?, Int32) -> OpaquePointer?)?) -> OpaquePointer? {
    var context = CFRunLoopSourceContext()
    context.perform = { _ in }
    return retained(CFRunLoopSourceCreate(nil, order, &context))
}

/// What programs want done about fonts that aren't there. It is kept, though nothing is ever activated.
private enum Activation {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var settings: [String: UInt32] = [:]

    static subscript(program: OpaquePointer?) -> UInt32 {
        get { lock.withLock { settings[string(program) ?? ""] ?? 0 } }
        set { lock.withLock { settings[string(program) ?? ""] = newValue } }
    }
}

/// Says whether fonts a program lacks are to be activated.
@c(CTFontManagerSetAutoActivationSetting)
public func setActivation(_ program: OpaquePointer?, _ setting: UInt32) { Activation[program] = setting }

/// Whether fonts a program lacks are to be activated.
@c(CTFontManagerGetAutoActivationSetting)
public func activation(_ program: OpaquePointer?) -> UInt32 { Activation[program] }
#endif

// The Mac's headers haven't these, but its library has.

/// The fonts the program registered that can be found by asking, or those that can't.
@c(CTFontManagerCopyRegisteredFontDescriptors)
public func registeredFonts(_ scope: UInt32, _ isEnabled: Bool) -> OpaquePointer? {
    guard scope == CTFontManagerScope.process.rawValue else { return retained(NSArray()) }
    let paths = FontCatalog.shared.registeredPaths
    return retained(bridged(FontCatalog.shared.entries.filter { entry in entry.location.path.map(paths.contains) ?? false && FontCatalog.shared.isEnabled(entry.name) == isEnabled }
        .map { NativeFontDescriptor($0) }))
}

/// Asset catalogs have no fonts here: each name is of one that isn't found.
@c(CTFontManagerRegisterFontsWithAssetNames)
public func registerAssets(_ names: OpaquePointer?, _ bundle: OpaquePointer?, _ scope: UInt32, _ isEnabled: Bool, _ handler: (@convention(block) (OpaquePointer, Bool) -> Bool)?) {
    FontRegistry.finish(handler, (object(names, as: NSArray.self) ?? []).map {
        NSError(domain: kCTFontManagerErrorDomain as String, code: CTFontManagerError.assetNotFound.rawValue, userInfo: ["CTFontManagerErrorFontAssetNameKey": $0])
    })
}

/// Gives a block the descriptors no font is for: there is no one to ask for more.
@c(CTFontManagerRequestFonts)
public func requestFonts(_ descriptors: OpaquePointer?, _ handler: (@convention(block) (OpaquePointer) -> Void)?) {
    guard let handler else { return }
    let missing = (object(descriptors, as: NSArray.self) ?? []).compactMap { NativeFontDescriptor.of($0) }.filter { $0.registrable == nil && FontCatalog.shared.matches($0.request()).isEmpty }
    withExtendedLifetime(bridged(missing)) { handler(unretained($0)!) }
}

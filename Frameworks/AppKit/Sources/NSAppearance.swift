#if os(macOS)
import AppKitPrivate
import Foundation

private enum AppearanceState {
    static let threadKey = "AppKit.NSAppearance.current"
    nonisolated(unsafe) static let lock = NSLock()
    nonisolated(unsafe) static var names: [String: NSAppearance] = [:]

    static func appearance(_ name: String) -> NSAppearance {
        lock.lock()
        defer { lock.unlock() }
        if let cached = names[name] { return cached }
        let appearance = NSAppearance()
        appearance.assignDescriptor(AppearanceDescriptor(name: name))
        names[name] = appearance
        return appearance
    }

    static var system: NSAppearance {
        let dark = UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
        return appearance(dark ? AppearanceDescriptor.darkAqua : AppearanceDescriptor.aqua)
    }

    static var override: NSAppearance? {
        get { Thread.current.threadDictionary[threadKey] as? NSAppearance }
        set {
            if let newValue { Thread.current.threadDictionary[threadKey] = newValue }
            else { Thread.current.threadDictionary.removeObject(forKey: threadKey) }
        }
    }
}

private final class AppearanceStorage {
    var descriptor = AppearanceDescriptor(name: AppearanceDescriptor.aqua)
}

@objc @implementation
extension NSAppearance {
    @nonobjc private let appearanceStorage = AppearanceStorage()

    @objc override init() { super.init() }

    @nonobjc final func assignDescriptor(_ descriptor: AppearanceDescriptor) {
        appearanceStorage.descriptor = descriptor
    }

    @objc(initWithAppearanceNamed:bundle:)
    init?(appearanceNamed name: NSAppearance.Name, bundle: Bundle?) {
        super.init()
        // QUIRK: an unbundled executable's main bundle can return a named
        // appearance even when no resource exists (macOS 27.0.1).
        // Bundled applications return nil if the appearance file is absent.
        guard bundle == nil, Bundle.main.bundleURL.pathExtension != "app" else { return nil }
        appearanceStorage.descriptor = AppearanceDescriptor(name: name.rawValue)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        guard let name = coder.decodeObject(of: NSString.self, forKey: "NSAppearanceName") as String? else { return nil }
        appearanceStorage.descriptor = AppearanceDescriptor(name: name)
    }

    @objc public class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(appearanceStorage.descriptor.name, forKey: "NSAppearanceName")
    }

    @objc var name: NSAppearance.Name { NSAppearance.Name(rawValue: appearanceStorage.descriptor.name) }

    @objc(_appearanceNamed:) private class func namedAppearance(_ name: NSAppearance.Name) -> NSAppearance? {
        let descriptor = AppearanceDescriptor(requestedName: name.rawValue)
        if descriptor.isStandard { return AppearanceState.appearance(descriptor.name) }
        return NSAppearance(appearanceNamed: name, bundle: nil)
    }

    @objc(currentAppearance) class var current: NSAppearance! {
        get { AppearanceState.override ?? AppearanceState.system }
        set { AppearanceState.override = newValue }
    }

    @objc(currentDrawingAppearance) class var currentDrawing: NSAppearance { AppearanceState.override ?? AppearanceState.system }

    @objc(performAsCurrentDrawingAppearance:)
    func perform(asCurrentDrawingAppearance block: () -> Void) {
        let previous = AppearanceState.override
        AppearanceState.override = self
        defer { AppearanceState.override = previous }
        block()
    }

    @objc var allowsVibrancy: Bool { appearanceStorage.descriptor.allowsVibrancy }

    @objc(bestMatchFromAppearancesWithNames:)
    func bestMatchFromAppearances(withNames appearances: [NSAppearance.Name]) -> NSAppearance.Name? {
        appearanceStorage.descriptor.bestMatch(in: appearances.map(\.rawValue)).map(NSAppearance.Name.init(rawValue:))
    }

    @nonobjc final class var systemAppearance: NSAppearance { AppearanceState.system }
}
#endif

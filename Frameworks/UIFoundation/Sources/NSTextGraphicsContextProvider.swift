import Foundation

// The process's text context provider: one class, which a framework over this
// one names before anything has asked for it, or the standard one. The class
// is private to the system. What is here was observed on macOS 27.0 and Mac
// Catalyst 27.0 and is pinned by TextGraphicsContextProviderTests, which runs
// against the system's too.

/// The numbers a provider is given for the framework that asks.
private let uiKitContext = 1

/// The provider class of the process, and whether it can still be named.
private final class ProviderClass: @unchecked Sendable {
    static let shared = ProviderClass()
    private let lock = NSLock()
    private var chosen: AnyClass?

    /// The class in use, which is the standard one from now on if none was named.
    var current: AnyClass {
        lock.withLock {
            if let chosen { return chosen }
            chosen = StandardTextGraphicsContextProvider.self
            return StandardTextGraphicsContextProvider.self
        }
    }

    /// Names the class, and says whether it is the one in use afterwards.
    func choose(_ type: AnyClass) -> Bool {
        lock.withLock {
            if chosen == nil { chosen = type }
            return chosen === type
        }
    }
}

/// The provider of a process that names none.
@objc(_NSStandardTextGraphicsContextProvider)
final class StandardTextGraphicsContextProvider: NSObject, NSTextGraphicsContextProviderProtocol {
    /// Nil: no framework here makes a context of this kind.
    @objc static func graphicsContext(forApplicationFrameworkContext context: Int) -> (any NSTextGraphicsContext)? { nil }

    /// `UIColor` for UIKit's number and `NSColor` for any other, or nil when that class is not loaded.
    @objc static func colorClass(forApplicationFrameworkContext context: Int) -> AnyClass? {
        NSClassFromString(context == uiKitContext ? "UIColor" : "NSColor")
    }
}

@objc @implementation
extension NSTextGraphicsContextProvider {
    /// QUIRK: the class can be named once, and only before it was first read: naming another later raises, and naming
    /// the same one again does not. A class without the protocol raises too, and so does nil.
    @objc class var textGraphicsContextProviderClass: AnyClass {
        get { ProviderClass.shared.current }
        set { choose(newValue, adopting: "NSTextGraphicsContextProvider", for: "textGraphicsContextProviderClass") }
    }

    /// QUIRK: true for the standard class only, even when the class that was named answers for colors.
    @objc class var textGraphicsContextProviderClassRespondsToColorQuery: Bool {
        ProviderClass.shared.current === StandardTextGraphicsContextProvider.self
    }

    /// QUIRK: the class of the contexts is the provider class: naming either names both.
    @objc class var textGraphicsContextClass: AnyClass {
        get { ProviderClass.shared.current }
        set { choose(newValue, adopting: "NSTextGraphicsContext", for: "textGraphicsContextClass") }
    }

    /// `NSColor`, under Mac Catalyst's UIKit too, or the color class there is when that is not loaded.
    @objc(__defaultColorClass) class func __defaultColorClass() -> AnyClass? {
        NSClassFromString("NSColor") ?? Kit.colorClass
    }

    /// Runs the block once, through the context when it can make itself the current one. The provider class is not read.
    @objc(setCurrentTextGraphicsContext:duringBlock:)
    class func setCurrentTextGraphicsContext(_ context: Any?, duringBlock block: () -> Void) {
        let selector = NSSelectorFromString("becomeCurrentGraphicsContextDuringBlock:")
        guard let object = context as? NSObject, object.responds(to: selector) else { return block() }
        typealias Become = @convention(c) (AnyObject, Selector, @convention(block) () -> Void) -> Void
        withoutActuallyEscaping(block) { block in
            unsafeBitCast(object.method(for: selector), to: Become.self)(object, selector, block)
        }
    }

    @nonobjc private static func choose(_ type: AnyClass?, adopting name: String, for property: String) {
        guard let type, let adopted = NSProtocolFromString(name), (type as? NSObject.Type)?.conforms(to: adopted) == true else {
            let given = type.map(NSStringFromClass) ?? "(null)"
            NSException(name: .invalidArgumentException, reason: "The class \(given) given for \(property) does not adopt \(name).").raise()
            return
        }
        if !ProviderClass.shared.choose(type) {
            NSException(name: .internalInconsistencyException, reason: "\(property) cannot become \(NSStringFromClass(type)): the class was already chosen.").raise()
        }
    }
}

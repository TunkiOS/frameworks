import CoreGraphics
import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAContext {
    @nonobjc private var identifier: UInt32 = 0
    @nonobjc private var optionsValue: [AnyHashable: Any]?
    @nonobjc private var root: CALayer?
    @nonobjc private var space: CGColorSpace? = CGColorSpaceCreateDeviceRGB()
    @nonobjc private var secureValue = false
    @nonobjc private var levelValue: Float = 0
    @nonobjc private var mask: UInt32 = 0
    @nonobjc private var note: Any?
    @nonobjc private var data: Any?

    /// Gives the context its id and options.
    @nonobjc private final func register(_ options: [AnyHashable: Any]?) {
        optionsValue = options
        identifier = ContextRegistry.shared.register(self)
    }

    /// Makes a context with an id of its own.
    @objc(initRemoteWithOptions:) init(remoteOptions options: [AnyHashable: Any]?) {
        super.init()
        register(options)
    }

    /// Makes a context with an id of its own.
    @objc(remoteContextWithOptions:) class func remoteContext(options: [AnyHashable: Any]?) -> CAContext {
        CAContext(remoteOptions: options)
    }

    /// Makes a context over a connection to the display server.
    @objc(contextWithCGSConnection:options:) class func context(cgsConnection connection: UInt32, options: [AnyHashable: Any]?) -> CAContext {
        remoteContext(options: options)
    }

    /// The live context with an id.
    @objc(contextWithId:) class func context(id: UInt32) -> CAContext? {
        ContextRegistry.shared.object(id) as? CAContext
    }

    /// Every live context.
    @objc class func allContexts() -> [CAContext] {
        ContextRegistry.shared.all().compactMap { $0 as? CAContext }
    }

    /// The context's id.
    @objc var contextId: UInt32 { identifier }
    /// Whether the context has not been invalidated: always, as a dropped layer leaves it listed.
    @objc(valid) var isValid: Bool { @objc(isValid) get { true } }
    /// The options it was made with.
    @objc var options: [AnyHashable: Any]? { optionsValue }
    /// The root layer that is shown.
    @objc var layer: CALayer? {
        get { root }
        set { root = newValue }
    }
    /// The color space the layers are shown in.
    @objc var colorSpace: CGColorSpace? {
        get { space }
        set { space = newValue }
    }
    /// Whether what it shows is kept from screen captures.
    @objc(secure) var isSecure: Bool {
        @objc(isSecure) get { secureValue }
        @objc(setSecure:) set { secureValue = newValue }
    }
    /// The level it is shown at.
    @objc var level: Float {
        get { levelValue }
        set { levelValue = newValue }
    }
    /// The events it receives.
    @objc var eventMask: UInt32 {
        get { mask }
        set { mask = newValue }
    }
    /// A note about the context.
    @objc var annotation: Any? {
        get { note }
        set { note = newValue }
    }
    /// Data carried with the context.
    @objc var payload: Any? {
        get { data }
        set { data = newValue }
    }

    /// Drops the root layer; the context stays, with its id.
    @objc func invalidate() { root = nil }
}

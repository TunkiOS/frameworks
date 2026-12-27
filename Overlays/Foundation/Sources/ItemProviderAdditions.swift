// NSItemProvider's Swift API for values that are bridged to an object which can
// be read from or written to a provider: String and URL.

/// The provider's methods for a class of objects, by selector: as Swift
/// imports them, they have the names of those here.
@objc private protocol ObjectProvider {
    @objc(canLoadObjectOfClass:)
    func canLoad(_ type: AnyClass) -> Bool

    @objc(loadObjectOfClass:completionHandler:)
    func load(_ type: AnyClass, completion: @escaping @Sendable (AnyObject?, NSError?) -> Void) -> Progress

    @objc(registerObjectOfClass:visibility:loadHandler:)
    func register(_ type: AnyClass, visibility: NSItemProviderRepresentationVisibility,
                  load: @escaping @Sendable (@escaping @Sendable (AnyObject?, NSError?) -> Void) -> Progress?)
}

@available(macOS 10.13, iOS 11.0, watchOS 4.0, tvOS 11.0, *)
extension NSItemProvider {
    private var objects: any ObjectProvider { unsafeBitCast(self, to: (any ObjectProvider).self) }

    /// Whether the provider has something a value of the type can be read
    /// from.
    public func canLoadObject<T: _ObjectiveCBridgeable>(ofClass type: T.Type) -> Bool where T._ObjectiveCType: NSItemProviderReading {
        objects.canLoad(T._ObjectiveCType.self)
    }

    /// Reads a value of the type. The handler is given it, or why there is
    /// none, on a queue of the provider's.
    @preconcurrency
    public func loadObject<T: _ObjectiveCBridgeable>(ofClass type: T.Type, completionHandler: @escaping @Sendable (T?, (any Error)?) -> Void) -> Progress where T._ObjectiveCType: NSItemProviderReading {
        objects.load(T._ObjectiveCType.self) { object, error in
            var value: T?
            if let object = object as? T._ObjectiveCType {
                _ = T._conditionallyBridgeFromObjectiveC(object, result: &value)
            }
            completionHandler(value, error)
        }
    }

    /// Registers a value of the type, which the closure makes when it is asked
    /// for and gives to the handler it gets, before it returns.
    @preconcurrency
    public func registerObject<T: _ObjectiveCBridgeable>(ofClass type: T.Type, visibility: NSItemProviderRepresentationVisibility,
                                                         loadHandler: @escaping @Sendable (@Sendable (T?, (any Error)?) -> Void) -> Progress?) where T._ObjectiveCType: NSItemProviderWriting {
        objects.register(T._ObjectiveCType.self, visibility: visibility) { completion in
            loadHandler { value, error in completion(value?._bridgeToObjectiveC(), error as NSError?) }
        }
    }
}

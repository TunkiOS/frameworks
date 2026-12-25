/// The descriptors that say which object of an application is meant, and how they are resolved.
public enum Specifier {
    private static func key(_ text: String) -> UInt32 { fourCharCode(text) }

    /// An object specifier: the class of the object wanted, what holds it, and how it is picked there.
    public static func object(desiredClass: UInt32, container: Descriptor, keyForm: UInt32, keyData: Descriptor) -> Descriptor {
        Descriptor(type: Code.objectSpecifier, content: .record([
            Field(key: key("want"), value: .code(desiredClass)),
            Field(key: key("from"), value: container),
            Field(key: key("form"), value: .code(keyForm, as: Code.enumerated)),
            Field(key: key("seld"), value: keyData),
        ]))
    }

    /// A range, from one object to another.
    public static func range(start: Descriptor, stop: Descriptor) -> Descriptor {
        Descriptor(type: Code.range, content: .record([Field(key: key("star"), value: start), Field(key: key("stop"), value: stop)]))
    }

    /// A comparison of two operands.
    public static func comparison(operator comparison: UInt32, _ first: Descriptor, _ second: Descriptor) -> Descriptor {
        Descriptor(type: Code.comparison, content: .record([
            Field(key: key("relo"), value: .code(comparison, as: Code.enumerated)),
            Field(key: key("obj1"), value: first),
            Field(key: key("obj2"), value: second),
        ]))
    }

    /// Terms joined by a logical operator.
    public static func logical(operator logic: UInt32, terms: Descriptor) -> Descriptor {
        Descriptor(type: Code.logical, content: .record([
            Field(key: key("term"), value: terms),
            Field(key: key("logc"), value: .code(logic, as: Code.enumerated)),
        ]))
    }

    /// What an accessor is asked: the class wanted, the token of what holds the object and its class, and how the
    /// object is picked.
    public struct Request: Sendable, Equatable {
        /// The class of the object wanted.
        public var desiredClass: UInt32
        /// The token of what holds it, which has no value for the application itself.
        public var container: Descriptor
        /// The class of what holds it.
        public var containerClass: UInt32
        /// The form of the key.
        public var keyForm: UInt32
        /// The key.
        public var keyData: Descriptor

        /// A request from its parts.
        public init(desiredClass: UInt32, container: Descriptor, containerClass: UInt32, keyForm: UInt32, keyData: Descriptor) {
            self.desiredClass = desiredClass
            self.container = container
            self.containerClass = containerClass
            self.keyForm = keyForm
            self.keyData = keyData
        }
    }

    /// Resolves an object specifier to a token: from the outermost container inwards, each step asks an accessor
    /// for the token of the object in the container found before it.
    public static func resolve(_ specifier: Descriptor, accessor: (Request) throws(Failure) -> Descriptor) throws(Failure) -> Descriptor {
        try resolveWithClass(specifier, accessor: accessor).token
    }

    private static func resolveWithClass(_ specifier: Descriptor, accessor: (Request) throws(Failure) -> Descriptor) throws(Failure) -> (token: Descriptor, desiredClass: UInt32) {
        guard specifier.type == Code.objectSpecifier, case .record = specifier.content else { throw .notAnObjectSpecifier }
        guard let desiredClass = try? specifier.value(forKey: key("want")).codeValue,
              let keyForm = try? specifier.value(forKey: key("form")).codeValue,
              let keyData = try? specifier.value(forKey: key("seld")) else { throw .notAnObjectSpecifier }
        let from = (try? specifier.value(forKey: key("from"))) ?? .null
        var container = Descriptor.null
        var containerClass = Code.null
        if from.type == Code.objectSpecifier {
            (container, containerClass) = try resolveWithClass(from, accessor: accessor)
        } else if from.type != Code.null {
            container = from
            containerClass = from.type
        }
        let request = Request(desiredClass: desiredClass, container: container, containerClass: containerClass, keyForm: keyForm, keyData: keyData)
        return (try accessor(request), desiredClass)
    }
}

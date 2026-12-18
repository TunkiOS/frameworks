// XPCEndpoint: a connection's address, as a value. It codes as its object
// in an XPC message and can't be coded by other coders.

/// An address another process can connect a session to.
public struct XPCEndpoint {
    /// The endpoint object.
    public let _endpoint: xpc_endpoint_t

    /// Wraps an existing XPC object.
    public init(_ endpoint: xpc_endpoint_t) {
        _endpoint = endpoint
    }
}

extension XPCEndpoint: Equatable, Hashable {
    /// Whether both refer to equal XPC objects.
    public static func == (a: XPCEndpoint, b: XPCEndpoint) -> Bool {
        xpc_equal(a._endpoint, b._endpoint)
    }

    /// Hashes the underlying object.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(xpc_hash(_endpoint))
    }
}

extension XPCEndpoint: CustomDebugStringConvertible {
    /// A textual description for debugging.
    public var debugDescription: String {
        Objects.describe(_endpoint)
    }
}

extension XPCEndpoint: Codable {
    /// Encodes as its XPC object; only XPC message coders accept it.
    public func encode(to encoder: any Encoder) throws {
        guard let encoder = encoder as? ObjectEncoder else {
            throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath,
                                                         debugDescription: "An XPCEndpoint is encoded only in an XPC message"))
        }
        encoder.result = _endpoint
    }

    /// Decodes from an XPC object; only XPC message decoders accept it.
    public init(from decoder: any Decoder) throws {
        guard let decoder = decoder as? ObjectDecoder, decoder.object.isType(XPC_TYPE_ENDPOINT) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "An XPCEndpoint is decoded only from an XPC message"))
        }
        _endpoint = decoder.object
    }
}

extension XPCEndpoint: @unchecked Sendable {}

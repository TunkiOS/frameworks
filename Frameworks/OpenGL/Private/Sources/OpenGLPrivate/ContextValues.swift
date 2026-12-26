/// The parameters and switches of a context, by the numbers of `CGLContextParameter` and `CGLContextEnable`. They are kept, and
/// start as macOS 27.0's do; the engine has none of them.
public struct ContextValues: Sendable {
    private var parameters: [Int32: [Int32]] = [
        200: [0, 0, 0, 0], 222: [1], 226: [0], 228: [0], 235: [0], 304: [0, 0], 306: [0], 318: [1], 319: [1], 608: [1],
    ]
    private var switches: [Int32: Bool] = [201: false, 203: false, 221: true, 301: false, 305: false, 307: true, 313: false, 316: false]
    private let fixed: [Int32: Int32]

    public init(isSoftware: Bool = false) {
        let accelerated: Int32 = isSoftware ? 0 : 1
        fixed = [
            224: 7800,                                 // the size of a context's table of functions
            309: isSoftware ? Renderer.software : Renderer.identifier, 310: accelerated, 311: accelerated,
            314: 0, 315: 1, 317: 0,
        ]
    }

    /// How many numbers a parameter has.
    public static func count(of parameter: Int32) -> Int { parameter == 200 ? 4 : parameter == 304 ? 2 : 1 }

    public func parameter(_ name: Int32) throws(Failure) -> [Int32] {
        if let values = parameters[name] { return values }
        if let value = fixed[name] { return [value] }
        // Opacity is a window's, of which there is none; what is only an order or a request has no value.
        throw name == 236 ? .drawable : .enumeration
    }

    /// Changes one, or does nothing for those that only tell something.
    public mutating func setParameter(_ name: Int32, _ values: [Int32]) throws(Failure) {
        if parameters[name] != nil {
            parameters[name] = values
        } else if fixed[name] == nil, ![236, 308, 320].contains(name) {
            throw .value
        }
    }

    public func isEnabled(_ name: Int32) throws(Failure) -> Bool {
        guard let value = switches[name] else { throw .enumeration }
        return value
    }

    public mutating func enable(_ name: Int32, _ isOn: Bool) throws(Failure) {
        guard switches[name] != nil else { throw .value }
        switches[name] = isOn
    }
}

/// The settings of the whole library, by the numbers of `CGLGlobalOption`.
public struct GlobalOptions: Sendable {
    private var values: [Int32: Int32] = [501: 5, 502: 0, 503: 1, 504: 0, 505: 1, 506: 0]

    public init() {}

    public func value(of option: Int32) throws(Failure) -> Int32 {
        guard let value = values[option] else { throw .enumeration }
        return value
    }

    /// Changes one. Two are orders, to forget pixel formats and to start again, and stay 0.
    public mutating func set(_ option: Int32, _ value: Int32) throws(Failure) {
        guard values[option] != nil else { throw .enumeration }
        guard option != 501 || value >= 0 else { throw .value }
        if option != 502, option != 504 { values[option] = option == 501 ? value : value == 0 ? 0 : 1 }
    }
}

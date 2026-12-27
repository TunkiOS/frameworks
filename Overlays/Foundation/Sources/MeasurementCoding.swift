// A measurement's coded form: its value, and its unit's symbol with, for a
// unit of a dimension, the two numbers of the linear converter to the base
// unit. A unit with no such converter has no coded form.

extension Measurement: Codable {
    private enum Part: String, CodingKey { case value, unit }

    /// Reads the value and a new unit of the type.
    public init(from decoder: any Decoder) throws {
        let parts = try decoder.container(keyedBy: Part.self)
        let amount = try parts.decode(Double.self, forKey: .value)
        guard parts.contains(.unit) else {
            throw DecodingError.keyNotFound(Part.unit, .init(codingPath: parts.codingPath, debugDescription: "The measurement has no unit"))
        }
        let unit = try _UnitCoding.unit(UnitType.self, from: parts.superDecoder(forKey: .unit))
        self.init(value: amount, unit: unit)
    }

    /// Writes the value and what describes the unit.
    public func encode(to encoder: any Encoder) throws {
        var parts = encoder.container(keyedBy: Part.self)
        try parts.encode(value, forKey: .value)
        try _UnitCoding.encode(unit, to: parts.superEncoder(forKey: .unit))
    }
}

extension Measurement: CustomReflectable {
    /// The value, then the unit's symbol.
    public var customMirror: Mirror {
        Mirror(self, children: ["value": value, "unit": unit.symbol], displayStyle: .struct)
    }
}

/// The initializers of the unit classes, which a class known only while the
/// program runs is made with.
@objc private protocol _UnitMaking {
    init(symbol: String)
    init(symbol: String, converter: UnitConverter)
}

private enum _UnitCoding {
    enum Part: String, CodingKey { case symbol, converter }
    enum Line: String, CodingKey { case coefficient, constant }

    static func unit<U: Unit>(_ type: U.Type, from decoder: any Decoder) throws -> U {
        let maker = unsafeBitCast(type as AnyClass, to: (any _UnitMaking.Type).self)
        let parts = try decoder.container(keyedBy: Part.self)
        let symbol = try parts.decode(String.self, forKey: .symbol)
        guard type is Dimension.Type else { return maker.init(symbol: symbol) as AnyObject as! U }
        let line = try parts.nestedContainer(keyedBy: Line.self, forKey: .converter)
        let converter = UnitConverterLinear(coefficient: try line.decode(Double.self, forKey: .coefficient),
                                            constant: try line.decode(Double.self, forKey: .constant))
        return maker.init(symbol: symbol, converter: converter) as AnyObject as! U
    }

    static func encode(_ unit: Unit, to encoder: any Encoder) throws {
        var parts = encoder.container(keyedBy: Part.self)
        try parts.encode(unit.symbol, forKey: .symbol)
        guard let dimension = unit as? Dimension else { return }
        guard let converter = dimension.converter as? UnitConverterLinear else {
            throw EncodingError.invalidValue(unit, .init(codingPath: encoder.codingPath,
                                                         debugDescription: "The unit's converter is not linear"))
        }
        var line = parts.nestedContainer(keyedBy: Line.self, forKey: .converter)
        try line.encode(converter.coefficient, forKey: .coefficient)
        try line.encode(converter.constant, forKey: .constant)
    }
}

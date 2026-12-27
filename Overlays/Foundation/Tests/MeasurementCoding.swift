// The coded form and mirror of a measurement. The expectations were observed
// with Apple's Foundation on macOS 27.0.1.
import Foundation

nonisolated(unsafe) var failures = 0
func expect<T: Equatable>(_ got: T, _ wanted: T, _ what: String) {
    if got != wanted { failures += 1; print("FAIL \(what): \(got), not \(wanted)") }
}
func json<T: Encodable>(_ value: T) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    return String(decoding: try encoder.encode(value), as: UTF8.self)
}
func missing(_ text: String) -> String {
    do {
        _ = try JSONDecoder().decode(Measurement<UnitLength>.self, from: Data(text.utf8))
        return "nothing"
    } catch DecodingError.keyNotFound(let key, let context) {
        return (context.codingPath + [key]).map(\.stringValue).joined(separator: ".")
    } catch { return "\(error)" }
}

expect(try json(Measurement(value: 2, unit: UnitSpeed.kilometersPerHour)),
       #"{"unit":{"converter":{"coefficient":0.277778,"constant":0},"symbol":"km/h"},"value":2}"#, "a speed")
expect(try json(Measurement(value: 2, unit: UnitTemperature.celsius)),
       #"{"unit":{"converter":{"coefficient":1,"constant":273.15},"symbol":"°C"},"value":2}"#, "a temperature")
expect(try json(Measurement(value: 2, unit: Unit(symbol: "zz"))), #"{"unit":{"symbol":"zz"},"value":2}"#, "a unit of no dimension")

let text = #"{"value":2,"unit":{"symbol":"q","converter":{"coefficient":5,"constant":1}}}"#
let length = try JSONDecoder().decode(Measurement<UnitLength>.self, from: Data(text.utf8))
expect(length.value, 2, "the value")
expect(length.unit.symbol, "q", "the symbol")
expect(type(of: length.unit) == UnitLength.self, true, "the unit's class")
expect((length.unit.converter as? UnitConverterLinear)?.coefficient, 5, "the coefficient")
expect((length.unit.converter as? UnitConverterLinear)?.constant, 1, "the constant")
let plain = try JSONDecoder().decode(Measurement<Unit>.self, from: Data(text.utf8))
expect(plain.unit.symbol, "q", "a unit of no dimension")

expect(missing(#"{"unit":{"symbol":"q","converter":{"coefficient":5,"constant":1}}}"#), "value", "no value")
expect(missing(#"{"value":2}"#), "unit", "no unit")
expect(missing(#"{"value":2,"unit":{"converter":{"coefficient":5,"constant":1}}}"#), "unit.symbol", "no symbol")
expect(missing(#"{"value":2,"unit":{"symbol":"q"}}"#), "unit.converter", "no converter")
expect(missing(#"{"value":2,"unit":{"symbol":"q","converter":{"coefficient":5}}}"#), "unit.converter.constant", "no constant")

let mirror = Mirror(reflecting: Measurement(value: 2, unit: UnitLength.meters))
expect(mirror.children.map { "\($0.label ?? "") \($0.value)" }, ["value 2.0", "unit m"], "the mirror")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)

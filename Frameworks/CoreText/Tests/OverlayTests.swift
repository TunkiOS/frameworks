import CoreText
import Foundation

@available(macOS 26.0, *)
func checkLineHeights() {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    func json(_ value: some Encodable) -> String { String(decoding: try! encoder.encode(value), as: UTF8.self) }
    let heights: [(AttributedString.LineHeight, String)] = [
        (.variable, #"{"variable":{}}"#), (.normal, #"{"multiple":{"factor":1.2}}"#), (.tight, #"{"multiple":{"factor":1}}"#),
        (.loose, #"{"multiple":{"factor":1.5}}"#), (.leading(increase: 3), #"{"leading":{"increase":3}}"#),
        (.exact(points: 20), #"{"exact":{"points":20}}"#),
    ]
    for (height, expected) in heights {
        check(json(height) == #"{"baselineInterval":\#(expected)}"#, json(height))
        check(try! JSONDecoder().decode(AttributedString.LineHeight.self, from: Data(json(height).utf8)) == height)
    }
    check(AttributedString.LineHeight.loose == .multiple(factor: 1.5))
    check(json(AttributedString.TextAlignment.allCases) == #"[{"left":{}},{"center":{}},{"right":{}}]"#)
}

@available(macOS 26.0, *)
func checkAttributeNames() {
    typealias Scope = AttributeScopes.CoreTextAttributes
    check(Scope.LineHeightAttribute.name == "CoreText.LineHeight")
    check(Scope.LineHeightAttribute.runBoundaries == .paragraph)
    check(Scope.TextAlignmentAttribute.name == "CoreText.TextAlignment")
    check(Scope.TextAlignmentAttribute.runBoundaries == .paragraph)
}

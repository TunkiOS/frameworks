import CoreGraphics
import CoreImagePrivate
import Foundation

/// A built-in filter, for the Objective-C classes.
@objc(CIFXFilter) final class CIFXFilter: NSObject {
    private let definition: FilterDefinition

    private init(_ definition: FilterDefinition) { self.definition = definition }

    @objc(named:) class func named(_ name: String) -> CIFXFilter? { FilterCatalog.definition(named: name).map(CIFXFilter.init) }
    @objc(namesIn:) class func names(in categories: [String]) -> [String] { FilterCatalog.names(inCategories: categories) }
    @objc(words:) class func words(_ name: String) -> String { FilterCatalog.words(name) }

    @objc var name: String { definition.name }
    @objc var displayName: String { definition.displayName }
    @objc var summary: String { definition.summary }
    @objc var categories: [String] { definition.categories }

    /// The inputs: the key, the kind (`image`, `number`, `color`, `vector` or `transform`), the default as a number or numbers, and
    /// what else the attributes say, under the names the attributes have after `CIAttribute`.
    @objc var inputs: [[String: Any]] {
        definition.inputs.map { input in
            var out: [String: Any] = ["key": input.key, "Class": input.className, "DisplayName": input.displayName, "Description": input.summary]
            out["Type"] = input.type
            out["Min"] = input.minimum
            out["Max"] = input.maximum
            out["SliderMin"] = input.sliderMinimum
            out["SliderMax"] = input.sliderMaximum
            out["Identity"] = input.identity
            switch input.kind {
            case .image: out["kind"] = "image"
            case .number(let value): (out["kind"], out["default"]) = ("number", value)
            case .color(let r, let g, let b, let a): (out["kind"], out["default"]) = ("color", [r, g, b, a])
            case .vector(let values): (out["kind"], out["default"]) = ("vector", values)
            case .transform: out["kind"] = "transform"
            @unknown default: break
            }
            if input.defaultIsIdentity { out["same"] = true }
            return out
        }
    }

    /// The output for values by key: a node for an image, a number, or numbers for the rest. Values of another kind are left out.
    @objc(output:) func output(_ values: [String: Any]) -> CIFXNode? {
        var parameters = FilterParameters(values: [:], definition: definition)
        for input in definition.inputs {
            guard let value = values[input.key] else { continue }
            let numbers = (value as? [NSNumber])?.map { CGFloat(truncating: $0) } ?? []
            switch input.kind {
            case .image: if let image = value as? CIFXNode { parameters.values[input.key] = .image(image.node) }
            case .number: if let number = value as? NSNumber { parameters.values[input.key] = .number(number.doubleValue) }
            case .color:
                if numbers.count == 4 {
                    parameters.values[input.key] = .color(PixelColor(Float(numbers[0]), Float(numbers[1]), Float(numbers[2]), Float(numbers[3])))
                }
            case .vector: if value is [NSNumber] { parameters.values[input.key] = .vector(numbers) }
            case .transform:
                if numbers.count == 6 {
                    parameters.values[input.key] = .transform(CGAffineTransform(a: numbers[0], b: numbers[1], c: numbers[2], d: numbers[3],
                                                                               tx: numbers[4], ty: numbers[5]))
                }
            @unknown default: break
            }
        }
        return definition.output(parameters).map(CIFXNode.init)
    }
}

/// The numbers in a vector's or color's text, and text for numbers.
@objc(CIFXText) final class CIFXText: NSObject {
    @objc(numbers:) class func numbers(_ text: String) -> [NSNumber] { TextValues.numbers(in: text).map { $0 as NSNumber } }
    @objc(color:) class func color(_ text: String) -> [NSNumber] { TextValues.colorComponents(in: text).map { $0 as NSNumber } }
    @objc(join:) class func join(_ values: [NSNumber]) -> String { TextValues.join(values.map { CGFloat(truncating: $0) }) }
}

#if os(macOS)
import Foundation

// A set of compression options is a set of identifier strings; the standard
// ones are the four the class names, and any string makes an option of its own.

private let hideImagesName = "NSUserInterfaceCompressionOptionHideImages"
private let hideTextName = "NSUserInterfaceCompressionOptionHideText"
private let reduceMetricsName = "NSUserInterfaceCompressionOptionReduceMetrics"
private let breakEqualWidthsName = "NSUserInterfaceCompressionOptionBreakEqualWidths"
/// The archive key of the identifiers, as the system writes it (observed on macOS 27.0.1).
private let identifiersKey = "NSUserInterfaceCompressionOptionIdentifiers"

@objc @implementation
extension NSUserInterfaceCompressionOptions {
    private var identifiers: Set<String>

    @objc override init() {
        identifiers = []
        super.init()
    }

    @objc(initWithCoder:) public required init(coder: NSCoder) {
        let names = coder.decodeObject(of: [NSSet.self, NSString.self], forKey: identifiersKey) as? Set<String>
        identifiers = names ?? []
        super.init()
    }

    @objc(initWithIdentifier:) init(identifier: String) {
        identifiers = [identifier]
        super.init()
    }

    @objc(initWithCompressionOptions:) init(options: Set<NSUserInterfaceCompressionOptions>) {
        identifiers = options.reduce(into: Set<String>()) { $0.formUnion($1.identifiers) }
        super.init()
    }

    /// Writes the identifiers as a set.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(NSMutableSet(set: identifiers as NSSet), forKey: identifiersKey)
    }

    /// The options themselves, as they never change.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }

    @objc(containsOptions:) func contains(_ options: NSUserInterfaceCompressionOptions) -> Bool {
        options.identifiers.isSubset(of: identifiers)
    }

    @objc(intersectsOptions:) func intersects(_ options: NSUserInterfaceCompressionOptions) -> Bool {
        !identifiers.isDisjoint(with: options.identifiers)
    }

    @objc(empty) var isEmpty: Bool { @objc(isEmpty) get { identifiers.isEmpty } }

    @objc(optionsByAddingOptions:) func union(_ options: NSUserInterfaceCompressionOptions) -> NSUserInterfaceCompressionOptions {
        NSUserInterfaceCompressionOptions(options: [self, options])
    }

    @objc(optionsByRemovingOptions:) func subtracting(_ options: NSUserInterfaceCompressionOptions) -> NSUserInterfaceCompressionOptions {
        let result = NSUserInterfaceCompressionOptions()
        result.identifiers = identifiers.subtracting(options.identifiers)
        return result
    }

    @objc(hideImagesOption) class var hideImages: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions(identifier: hideImagesName) }
    @objc(hideTextOption) class var hideText: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions(identifier: hideTextName) }
    @objc(reduceMetricsOption) class var reduceMetrics: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions(identifier: reduceMetricsName) }
    @objc(breakEqualWidthsOption) class var breakEqualWidths: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions(identifier: breakEqualWidthsName) }

    @objc class var standardOptions: NSUserInterfaceCompressionOptions {
        let result = NSUserInterfaceCompressionOptions()
        result.identifiers = [hideImagesName, hideTextName, reduceMetricsName, breakEqualWidthsName]
        return result
    }

    /// Equal when the identifiers are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        (object as? NSUserInterfaceCompressionOptions)?.identifiers == identifiers
    }

    /// The same for equal sets.
    @objc public override var hash: Int { identifiers.reduce(0) { $0 ^ $1.hashValue } }

    /// The class, the address and the identifiers.
    @objc public override var description: String {
        "<NSUserInterfaceCompressionOptions: \(Unmanaged.passUnretained(self).toOpaque())> identifiers = \"\((identifiers as NSSet).description)\""
    }
}
#endif

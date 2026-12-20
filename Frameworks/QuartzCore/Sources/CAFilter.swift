import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAFilter {
    @nonobjc final let filter = FilterState()

    /// Makes an unnamed filter.
    @objc override init() {
        super.init()
    }

    /// Makes a filter of a kind.
    @objc(filterWithType:) class func filter(type: String) -> CAFilter {
        let made = CAFilter()
        made.filter.name = type
        return made
    }

    /// Makes a filter of a kind.
    @objc(filterWithName:) class func filter(name: String) -> CAFilter { filter(type: name) }

    /// The kinds of filter there are; none are listed here.
    @objc class func filterTypes() -> [String] { [] }

    /// The kind of filter.
    @objc var type: String { filter.name }

    /// The name of the filter, which is its kind until set.
    @objc var name: String {
        get { filter.name }
        set { filter.name = newValue }
    }

    /// Whether the filter applies.
    @objc(isEnabled) final func enabledGetter() -> Bool { filter.enabled }
    /// Whether the filter applies.
    @objc(enabled) var isEnabled: Bool {
        get { filter.enabled }
        set { filter.enabled = newValue }
    }

    /// An input, by key.
    @objc(valueForKey:) public override func value(forKey key: String) -> Any? { filter.inputs[key] }

    /// Sets an input by key; nil removes it.
    @objc(setValue:forKey:) public override func setValue(_ value: Any?, forKey key: String) { filter.inputs[key] = value }

    /// Gives inputs the values they start with; none have defaults here.
    @objc func setDefaults() {}

    /// A filter with the same name, state and inputs.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = CAFilter()
        made.filter.copyValues(from: filter)
        return made
    }
}

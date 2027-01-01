// Bounds on a content size category, and how much images grow at the accessibility sizes. Recorded on Mac Catalyst
// 27.0 through `UIView.minimumContentSizeCategory`, `maximumContentSizeCategory` and
// `appliedContentSizeCategoryLimitsDescription`, and through the size of a `UIImageView`.

/// The smallest and largest category something lets through.
public struct ContentSizeLimits: Equatable, Sendable {
    public private(set) var minimum: String?
    public private(set) var maximum: String?

    public init() {}

    /// Whether there is no bound.
    public var isEmpty: Bool { minimum == nil && maximum == nil }

    /// Sets the lower bound; the unspecified category and an empty string are no bound.
    public mutating func setMinimum(_ category: String?) {
        minimum = Self.bound(category)
        settle()
    }

    /// Sets the upper bound; the unspecified category and an empty string are no bound.
    public mutating func setMaximum(_ category: String?) {
        maximum = Self.bound(category)
        settle()
    }

    private static func bound(_ category: String?) -> String? {
        category == ContentSizeCategories.unspecified || category?.isEmpty == true ? nil : category
    }

    /// Where the bounds cross, the upper one wins, and the lower one stays there from then on.
    private mutating func settle() {
        guard let minimum, let maximum, ContentSizeCategories.compare(minimum, maximum) > 0 else { return }
        self.minimum = maximum
    }

    /// The category brought between the bounds; the unspecified one has no size to bring there.
    public func limited(_ category: String) -> String {
        guard category != ContentSizeCategories.unspecified else { return category }
        if let maximum, ContentSizeCategories.compare(category, maximum) > 0 { return maximum }
        if let minimum, ContentSizeCategories.compare(category, minimum) < 0 { return minimum }
        return category
    }

    /// One view on the way down, and the category it has.
    public struct Step {
        public var name: String
        public var category: String

        public init(name: String, category: String) {
            self.name = name
            self.category = category
        }
    }

    /// The categories on the way from the first step to the last, numbered down to 1. Every line shows these bounds,
    /// when there are any, whichever view the line is about.
    public func description(of steps: [Step]) -> String {
        var lines: [String] = []
        var before = "none"
        for (index, step) in steps.enumerated() {
            let number = String(steps.count - index)
            let category = Self.shortName(step.category)
            let values = isEmpty ? category
                : "\(minimum.map(Self.shortName) ?? "-") <= (\(before)->)\(category) <= \(maximum.map(Self.shortName) ?? "-")"
            lines.append((number.count < 2 ? " " : "") + "\(number). \(step.name): \(values)")
            before = category
        }
        lines.append("--> \(before)")
        return lines.joined(separator: "\n")
    }

    /// A category as the description writes it: `XL`, or `AX-XL` for an accessibility size.
    static func shortName(_ category: String) -> String {
        let common = "UICTContentSizeCategory", accessibility = common + "Accessibility"
        if category.hasPrefix(accessibility) { return "AX-" + category.dropFirst(accessibility.count) }
        return category.hasPrefix(common) ? String(category.dropFirst(common.count)) : category
    }
}

/// How much larger images are shown at the accessibility sizes, for a view that adjusts them.
public enum AccessibilityImageScale {
    /// The factor for a category: 1 up to the largest ordinary size, then growing with the text.
    public static func factor(for category: String) -> Double {
        switch ContentSizeCategories.ordered.firstIndex(of: category) {
        case 7: return 1.5
        case 8, 9: return 2
        case 10: return 2.5
        case 11: return 3
        default: return 1
        }
    }
}

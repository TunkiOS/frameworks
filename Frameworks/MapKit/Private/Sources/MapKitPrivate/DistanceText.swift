/// A distance in the unit and with the precision that people say it in.
public struct SpokenDistance: Equatable, Sendable {
    public enum Unit: Int, Sendable, CaseIterable {
        case meters, kilometers, feet, yards, miles
        public var meters: Double {
            switch self {
            case .meters: 1
            case .kilometers: 1000
            case .feet: 0.3048
            case .yards: 0.9144
            case .miles: 1609.344
            }
        }
    }
    public enum System: Int, Sendable { case metric, feet, yards }

    public var value: Double, unit: Unit
    /// Whether the value has a digit after the point.
    public var isFractional: Bool

    // QUIRK: the steps that distances are rounded to, and where the larger unit begins, are documented nowhere. Observed on macOS 27.0 with
    // each hundredth of a meter up to 1200 m, and pinned by the private tests ("distances").
    public init(meters: Double, system: System) {
        let small: Unit = system == .metric ? .meters : system == .feet ? .feet : .yards, large: Unit = system == .metric ? .kilometers : .miles
        let amount = meters / small.meters
        guard amount < (system == .yards ? 1000.0 / 3 : 950) else {
            let amount = meters / large.meters, tenths = (amount * 10).rounded() / 10
            (value, unit, isFractional) = tenths < 10 ? (tenths, large, true) : (amount.rounded(), large, false)
            return
        }
        let step: Double, isDown: Bool
        switch system {
        case .metric: (step, isDown) = amount < 5 ? (1, true) : amount < 30 ? (5, false) : amount < 100 ? (10, false) : amount < 500 ? (50, false) : (100, false)
        case .feet: (step, isDown) = amount < 30 ? (5, true) : amount < 100 ? (10, false) : amount < 500 ? (50, false) : (100, false)
        case .yards: (step, isDown) = amount < 15 ? (5, true) : (10, false)
        }
        (value, unit, isFractional) = ((amount / step).rounded(isDown ? .down : .toNearestOrAwayFromZero) * step, small, false)
    }

    /// The meters in a text such as "5 mi", or nil if there is no number or no unit.
    // QUIRK: the number ends at a comma, as observed on macOS 27.0 with "1,000 ft", which is one foot. Pinned by the private tests ("reading").
    public static func meters(in text: String) -> Double? {
        let text = text.drop { $0 == " " }
        let digits = text.prefix { ("0"..."9").contains($0) || $0 == "." || $0 == "-" }
        guard let number = Double(digits) else { return nil }
        let word = String(text.reversed().prefix { $0.isLetter }.reversed()).lowercased()
        let words: [Unit: Set<String>] = [.meters: ["m", "meter", "meters", "metre", "metres"], .kilometers: ["km", "kilometer", "kilometers", "kilometre", "kilometres"],
                                          .feet: ["ft", "foot", "feet"], .yards: ["yd", "yard", "yards"], .miles: ["mi", "mile", "miles"]]
        return words.first { $0.value.contains(word) }.map { number * $0.key.meters }
    }
}

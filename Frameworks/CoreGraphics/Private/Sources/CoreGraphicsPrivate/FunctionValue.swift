/// A caller-supplied function with optional input and output bounds.
public final class FunctionValue {
    /// Number of floating-point inputs and outputs.
    public let domainDimension: Int
    public let rangeDimension: Int
    private let domain: [Double]?
    private let range: [Double]?
    private let evaluate: ([Double]) -> [Double]
    private let release: () -> Void

    /// Records callback ownership and optional bound pairs.
    public init?(domainDimension: Int, domain: [Double]?, rangeDimension: Int, range: [Double]?,
                 evaluate: @escaping ([Double]) -> [Double], release: @escaping () -> Void = {}) {
        guard domainDimension > 0, domainDimension <= Int.max / 2,
              rangeDimension > 0, rangeDimension <= Int.max / 2,
              domain == nil || domain?.count == domainDimension * 2,
              range == nil || range?.count == rangeDimension * 2 else { return nil }
        self.domainDimension = domainDimension
        self.domain = domain
        self.rangeDimension = rangeDimension
        self.range = range
        self.evaluate = evaluate
        self.release = release
    }

    deinit { release() }

    private func bounded(_ values: [Double], by bounds: [Double]?) -> [Double] {
        guard let bounds else { return values }
        return values.enumerated().map { index, value in
            min(max(value, bounds[index * 2]), bounds[index * 2 + 1])
        }
    }

    /// Invokes the callback with bounded inputs and applies the range constraints to its output.
    public func callAsFunction(_ input: [Double]) -> [Double]? {
        guard input.count == domainDimension else { return nil }
        let output = evaluate(bounded(input, by: domain))
        guard output.count == rangeDimension else { return nil }
        return bounded(output, by: range)
    }
}

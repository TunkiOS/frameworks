/// Cellular service state on a host without a SIM or a radio.
public struct CellularService {
    /// Creates a cellular service description.
    public init() {}
    /// Identifier of the active data service.
    public var dataServiceIdentifier: String? { nil }
    /// Active radio access technology.
    public var currentRadioAccessTechnology: String? { nil }
    /// Radio access technology by cellular service.
    public var serviceCurrentRadioAccessTechnology: [String: String]? { nil }
}

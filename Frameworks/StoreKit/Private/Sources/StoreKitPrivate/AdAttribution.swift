/// The rules for what an ad says of itself, and the ads that are shown.
public struct AdAttribution: Sendable {
    /// With the values of SKANError.
    @frozen public enum Failure: Int, Error, Sendable {
        case missingValue, adNetworkMissing = 2, impressionNotFound = 4, invalidCampaign, invalidConversionValue
    }

    /// An ad as an app describes it, with nil for what it left out.
    public struct Impression: Sendable {
        public var network, identifier, signature, version: String?
        public var sourceApp, advertisedApp, campaign, source, timestamp: Int?
        public init() {}
    }

    private var shown: Set<String> = []

    public init() {}

    /// The numbers that a conversion value has, which are those of six bits.
    public static func check(conversionValue: Int) -> Failure? { (0..<64).contains(conversionValue) ? nil : .invalidConversionValue }

    /// Up to version 3 an ad has a campaign, and from 4 on a source identifier of four digits.
    public static func check(_ ad: Impression) -> Failure? {
        guard let network = ad.network, !network.isEmpty else { return .adNetworkMissing }
        guard ad.identifier != nil, ad.signature != nil, let version = ad.version, ad.sourceApp != nil, ad.advertisedApp != nil, ad.timestamp != nil else { return .missingValue }
        if (version.split(separator: ".").first.flatMap { Int($0) } ?? 0) >= 4 {
            guard let source = ad.source else { return .missingValue }
            return (0..<10000).contains(source) ? nil : .invalidCampaign
        }
        guard let campaign = ad.campaign else { return .missingValue }
        return (1...100).contains(campaign) ? nil : .invalidCampaign
    }

    public mutating func begin(_ ad: Impression) -> Failure? {
        if let failure = Self.check(ad) { return failure }
        shown.insert(ad.identifier!)
        return nil
    }

    public mutating func end(_ ad: Impression) -> Failure? {
        if let failure = Self.check(ad) { return failure }
        return shown.remove(ad.identifier!) == nil ? .impressionNotFound : nil
    }
}

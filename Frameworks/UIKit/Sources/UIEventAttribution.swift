import Foundation

@objc @implementation
extension UIEventAttribution {
    @nonobjc final let attributionRecord = EventAttributionRecord()

    /// QUIRK: an attribution made with nothing has an identifier of zero and
    /// no other value, though the properties are declared non-null; observed
    /// on Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc override init() { super.init() }

    /// Makes an attribution.
    @objc(initWithSourceIdentifier:destinationURL:sourceDescription:purchaser:)
    init(sourceIdentifier: UInt8, destinationURL: URL, sourceDescription: String, purchaser: String) {
        super.init()
        attributionRecord.sourceIdentifier = sourceIdentifier
        attributionRecord.destinationURL = destinationURL
        attributionRecord.sourceDescription = sourceDescription
        attributionRecord.purchaser = purchaser
    }

    /// The advertisement's identifier.
    @objc var sourceIdentifier: UInt8 { attributionRecord.sourceIdentifier }
    /// Where the advertisement leads.
    @objc var destinationURL: URL! { attributionRecord.destinationURL }
    /// The report endpoint the main bundle names.
    @objc var reportEndpoint: URL? {
        (Bundle.main.object(forInfoDictionaryKey: "NSAdvertisingAttributionReportEndpoint") as? String).flatMap(URL.init(string:))
    }
    /// The description.
    @objc var sourceDescription: String! { attributionRecord.sourceDescription }
    /// The purchaser.
    @objc var purchaser: String! { attributionRecord.purchaser }

    /// QUIRK: an attribution cannot change, so a copy is the attribution
    /// itself; observed on Mac Catalyst 27.0, pinned by runMotionTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// QUIRK: attributions are equal when all their values are; observed on
    /// Mac Catalyst 27.0, pinned by runNewValueTests.
    @objc(_compatIsEqual:) private func compatIsEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIEventAttribution else { return false }
        return other.attributionRecord.values == attributionRecord.values
    }

    /// The same for equal attributions.
    @objc(_compatHash) private func compatHash() -> Int { attributionRecord.values.hashValue }
}

/// An attribution's values.
final class EventAttributionRecord {
    var sourceIdentifier: UInt8 = 0
    var destinationURL: URL?
    var sourceDescription: String?
    var purchaser: String?

    /// The values, to compare.
    var values: [AnyHashable?] { [sourceIdentifier, destinationURL, sourceDescription, purchaser] }
}

@objc @implementation
extension UIEventAttributionView {
    /// QUIRK: the view takes no touches, so they reach what is under it;
    /// observed through isUserInteractionEnabled on Mac Catalyst 27.0,
    /// pinned by runMotionTests.
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
    }

    /// Makes the view from an archive; views are not read from archives
    /// here, so it starts with no frame, taking no touches.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
    }
}

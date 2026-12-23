import Foundation

private nonisolated(unsafe) let configuration = GEOCountryConfiguration()

@objc @implementation
extension GEOCountryConfiguration {
    @objc(sharedConfiguration)
    class func shared() -> Self { unsafeDowncast(configuration, to: self) }

    var countryCode: String? { Locale.current.region?.identifier }
}

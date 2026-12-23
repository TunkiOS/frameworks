import Foundation

/// Asks for the place an address names, or the address of a place. There is no service to ask here, so each request
/// fails as it does with no network.
@objc @implementation
extension CLGeocoder {
    /// The requests that have not been answered.
    @nonobjc private final var pending: [Request] = []

    public override init() { super.init() }

    @objc(geocoding) var isGeocoding: Bool { @objc(isGeocoding) get { !pending.isEmpty } }

    @nonobjc private final func answer(_ completionHandler: @escaping CLGeocodeCompletionHandler, _ code: CLError.Code = .network) {
        let request = Request(code)
        pending.append(request)
        DispatchQueue.main.async { [self] in
            pending.removeAll { $0 === request }
            completionHandler(nil, Shared.error(request.code))
        }
    }

    @objc(reverseGeocodeLocation:completionHandler:)
    func reverseGeocodeLocation(_ location: CLLocation, completionHandler: @escaping CLGeocodeCompletionHandler) { answer(completionHandler) }

    @objc(reverseGeocodeLocation:preferredLocale:completionHandler:)
    func reverseGeocodeLocation(_ location: CLLocation, preferredLocale locale: Locale?, completionHandler: @escaping CLGeocodeCompletionHandler) {
        answer(completionHandler)
    }

    @objc(geocodeAddressDictionary:completionHandler:)
    func geocodeAddressDictionary(_ addressDictionary: [AnyHashable: Any], completionHandler: @escaping CLGeocodeCompletionHandler) {
        answer(completionHandler, addressDictionary.isEmpty ? .geocodeFoundNoResult : .network)
    }

    @objc(geocodeAddressString:completionHandler:)
    func geocodeAddressString(_ addressString: String, completionHandler: @escaping CLGeocodeCompletionHandler) {
        answer(completionHandler, addressString.isEmpty ? .geocodeFoundNoResult : .network)
    }

    @objc(geocodeAddressString:inRegion:completionHandler:)
    func geocodeAddressString(_ addressString: String, in region: CLRegion?, completionHandler: @escaping CLGeocodeCompletionHandler) {
        geocodeAddressString(addressString, completionHandler: completionHandler)
    }

    @objc(geocodeAddressString:inRegion:preferredLocale:completionHandler:)
    func geocodeAddressString(_ addressString: String, in region: CLRegion?, preferredLocale locale: Locale?,
                              completionHandler: @escaping CLGeocodeCompletionHandler) {
        geocodeAddressString(addressString, completionHandler: completionHandler)
    }

    func cancelGeocode() {
        for request in pending { request.code = .geocodeCanceled }
        pending = []
    }
}

/// A request, and how it will fail.
private final class Request {
    var code: CLError.Code
    init(_ code: CLError.Code) { self.code = code }
}

/// What CLGeocoderContacts.m calls.
@_cdecl("CLGeocoderAsk")
func ask(_ geocoder: CLGeocoder, _ completionHandler: @escaping CLGeocodeCompletionHandler) {
    geocoder.geocodeAddressString("address", completionHandler: completionHandler)
}

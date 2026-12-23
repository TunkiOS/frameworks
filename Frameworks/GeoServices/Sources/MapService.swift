import Foundation
import GeoServicesPrivate

@objc @implementation
extension GEOMapServiceTraits {
    var displayRegion: String?
    var hasDisplayRegion: Bool { displayRegion != nil }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any {
        let copy = GEOMapServiceTraits()
        copy.displayRegion = displayRegion
        return copy
    }
    public override func isEqual(_ object: Any?) -> Bool { (object as? GEOMapServiceTraits).map { $0.displayRegion == displayRegion } ?? false }
    public override var hash: Int { displayRegion.hashValue }
}

/// A request that finds nothing.
private final class Ticket: NSObject, GEOMapServiceTicket {
    private let state = TicketState()

    @objc(submitWithHandler:auditToken:timeout:networkActivity:queue:)
    func submit(handler: @escaping ([Any]?, (any Error)?) -> Void, auditToken: Any?, timeout: Int64, networkActivity: ((Bool) -> Void)?, queue: DispatchQueue?) {
        let state = state
        nonisolated(unsafe) let handler = handler
        (queue ?? .main).async {
            // Core Location's codes: 8 is for a search that found nothing, and 10 for one that was given up.
            handler(nil, NSError(domain: "kCLErrorDomain", code: state.answer == .cancelled ? 10 : 8))
        }
    }
    func cancel() { state.cancel() }
}

private nonisolated(unsafe) let service = GEOMapService()

@objc @implementation
extension GEOMapService {
    @objc(sharedService)
    class func shared() -> Self { unsafeDowncast(service, to: self) }

    func defaultTraits() -> GEOMapServiceTraits { GEOMapServiceTraits() }

    @objc(ticketForForwardGeocodeString:maxResults:traits:)
    func ticket(forForwardGeocodeString string: String, maxResults: UInt32, traits: GEOMapServiceTraits?) -> any GEOMapServiceTicket { Ticket() }
    @objc(ticketForReverseGeocodeCoordinate:shiftLocationsIfNeeded:traits:)
    func ticket(forReverseGeocodeCoordinate coordinate: GEOLocationCoordinate2D, shiftLocationsIfNeeded shift: Bool, traits: GEOMapServiceTraits?) -> any GEOMapServiceTicket { Ticket() }
    @objc(ticketForReverseGeocodeCoordinate:shiftLocationsIfNeeded:preserveOriginalLocation:traits:)
    func ticket(forReverseGeocodeCoordinate coordinate: GEOLocationCoordinate2D, shiftLocationsIfNeeded shift: Bool, preserveOriginalLocation preserve: Bool, traits: GEOMapServiceTraits?) -> any GEOMapServiceTicket { Ticket() }
}

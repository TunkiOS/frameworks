import Testing
@testable import CoreTelephonyPrivate


@Test func noCellularService() {
    let service = CellularService()
    #expect(service.dataServiceIdentifier == nil)
    #expect(service.currentRadioAccessTechnology == nil)
    #expect(service.serviceCurrentRadioAccessTechnology == nil)
}

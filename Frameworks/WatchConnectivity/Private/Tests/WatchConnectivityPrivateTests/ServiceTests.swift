import Testing
@testable import WatchConnectivityPrivate


@Test func unavailableSession() {
    let session = UnavailableSession()
    #expect(!session.isSupported)
    #expect(session.applicationContext.isEmpty)
    #expect(session.receivedApplicationContext.isEmpty)
    #expect(session.failure.domain == "WCErrorDomain")
    #expect(session.failure.code == 7002)
}

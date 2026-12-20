import Testing
@testable import PushKitPrivate

@Test func registrationIsKeptWithoutToken() {
    let registration = PushRegistration()
    #expect(registration.desiredTypes == nil)
    registration.desiredTypes = ["PKPushTypeVoIP"]
    #expect(registration.desiredTypes == ["PKPushTypeVoIP"])
    #expect(registration.token(forType: "PKPushTypeVoIP") == nil)
    #expect(UnavailablePush.token.isEmpty)
    #expect(UnavailablePush.payload.isEmpty)
    #expect(!UnavailablePush.mustReport)
}

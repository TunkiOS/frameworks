import Testing
@testable import LocalAuthenticationPrivate


@Test func unavailableAuthentication() {
    let context = AuthenticationContext()
    #expect(!context.canEvaluate(policy: 1))
    context.evaluate(policy: 1) { success, error in
        #expect(!success)
        #expect(error?.domain == "com.apple.LocalAuthentication")
        #expect(error?.code == -5)
    }
    #expect(!context.setCredential(nil, type: 0))
    #expect(!context.isCredentialSet(type: 0))
}

import Foundation
import Testing
@testable import LocalAuthenticationPrivate

@Test func policiesFailWithTheirOwnReasons() {
    let context = AuthenticationContext()
    #expect(!context.canEvaluate(policy: 1))
    #expect(context.failure(forPolicy: 1)?.code == -6)
    #expect(context.failure(forPolicy: 2)?.code == -5)
    #expect(context.failure(forPolicy: 3)?.code == -11)
    #expect(context.failure(forPolicy: 4)?.code == -11)
    #expect(context.failure(forPolicy: 99)?.code == -1)
    #expect(context.failure(forPolicy: 2)?.domain == "com.apple.LocalAuthentication")
}

@Test func evaluationReportsFailureOnce() {
    let context = AuthenticationContext()
    var calls = 0
    context.evaluate(policy: 2) { success, error in
        calls += 1
        #expect(!success)
        #expect(error?.code == -5)
    }
    #expect(calls == 1)
}

@Test func interactionNotAllowedWins() {
    let context = AuthenticationContext()
    context.interactionNotAllowed = true
    context.evaluate(policy: 2) { _, error in #expect(error?.code == -1004) }
}

@Test func invalidatedContextRefusesEverything() {
    let context = AuthenticationContext()
    context.invalidate()
    #expect(context.failure(forPolicy: 2)?.code == -10)
    #expect(!context.setCredential(nil, type: 0))
    context.evaluateAccessControl { success, error in
        #expect(!success)
        #expect(error?.code == -10)
    }
}

@Test func credentialsAreRememberedPerKind() {
    let context = AuthenticationContext()
    #expect(!context.isCredentialSet(type: 0))
    #expect(context.setCredential(Data([1, 2]), type: 0))
    #expect(context.isCredentialSet(type: 0))
    #expect(!context.isCredentialSet(type: -3))
    #expect(context.setCredential(nil, type: 0))
    #expect(!context.isCredentialSet(type: 0))
    #expect(!context.setCredential(Data([1]), type: 42))
}

@Test func rightsCannotBeAuthorizedWithoutAPasscode() {
    let right = RightModel(requirement: .biometry)
    #expect(right.phase == .unknown)
    right.authorize { #expect($0?.code == -5) }
    #expect(right.phase == .notAuthorized)
    right.checkCanAuthorize { #expect($0?.code == -5) }
    var done = false
    right.deauthorize { done = true }
    #expect(done)
}

@Test func storeKeepsCopiesByIdentifier() {
    let store = RightStoreModel()
    let right = RightModel()
    right.tag = 7
    let saved = store.save(right, identifier: "a", secret: Data([9]))
    #expect(saved.right !== right)
    #expect(saved.right.tag == 7)
    #expect(store.right(forIdentifier: "a") === saved)
    saved.loadSecret { data, error in
        #expect(data == nil)
        #expect(error?.code == -1)
    }
    #expect(store.remove(identifier: "a"))
    #expect(!store.remove(identifier: "a"))
    _ = store.save(right, identifier: "b")
    store.removeAll()
    #expect(store.right(forIdentifier: "b") == nil)
}

@Test func environmentTellsObserversOnlyOfChanges() {
    let model = EnvironmentModel()
    var olds: [EnvironmentSnapshot] = []
    let token = model.addObserver { olds.append($0) }
    model.update(EnvironmentSnapshot())
    #expect(olds.isEmpty)
    var changed = EnvironmentSnapshot()
    changed.passcodeIsSet = true
    model.update(changed)
    #expect(olds.count == 1)
    #expect(olds[0].passcodeIsSet == false)
    model.removeObserver(token)
    model.update(EnvironmentSnapshot())
    #expect(olds.count == 1)
}

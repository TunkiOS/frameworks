import Foundation
import LocalAuthentication

let context = LAContext()
var error: NSError?
precondition(!context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error))
precondition(error?.code == LAError.passcodeNotSet.rawValue)
precondition(error?.domain == LAErrorDomain)
precondition(!context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error))
precondition(error?.code == LAError.biometryNotAvailable.rawValue)
var completed = false
context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Test") { success, failure in
    precondition(!success)
    precondition((failure as NSError?)?.code == -5)
    completed = true
}
precondition(completed)
precondition(context.biometryType == .none)
context.localizedReason = "Authentication test"
precondition(context.localizedReason == "Authentication test")
precondition(context.domainState.biometry.stateHash == nil)
precondition(context.domainState.companion.availableCompanionTypes.isEmpty)
precondition(LATouchIDAuthenticationMaximumAllowableReuseDuration == 300)

let state = LAEnvironment.currentUser.state
precondition(state.biometry == nil)
precondition(state.userPassword?.isSet == false)
precondition(state.companions.isEmpty)

let right = LARight(requirement: .biometry(fallback: .devicePasscode))
precondition(right.state == .unknown)
var rightDone = false
right.authorize(localizedReason: "Test") { failure in
    precondition((failure as NSError?)?.code == -5)
    rightDone = true
}
precondition(rightDone && right.state == .notAuthorized)

var stored: LAPersistedRight?
LARightStore.shared.saveRight(right, identifier: "test") { saved, failure in
    precondition(failure == nil)
    stored = saved
}
precondition(stored != nil)
LARightStore.shared.right(forIdentifier: "test") { found, failure in
    precondition(found != nil && failure == nil)
}
LARightStore.shared.removeRight(forIdentifier: "test") { precondition($0 == nil) }
LARightStore.shared.right(forIdentifier: "test") { found, failure in
    precondition(found == nil && failure != nil)
}
print("LocalAuthentication ok")

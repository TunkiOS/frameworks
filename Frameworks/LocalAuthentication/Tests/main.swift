import Foundation
import LocalAuthentication

let context = LAContext()
var error: NSError?
precondition(!context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error))
precondition(error?.code == -5)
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

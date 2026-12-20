import Foundation
import WatchConnectivity

precondition(!WCSession.isSupported())
let session = WCSession.default
precondition(session === WCSession.default)
precondition(!session.isReachable)
precondition(session.applicationContext.isEmpty)
do {
    try session.updateApplicationContext(["message": "test"])
    preconditionFailure("Unsupported update succeeded")
} catch {
    precondition((error as NSError).code == 7002)
}
var completed = false
session.sendMessage([:], replyHandler: nil) { error in
    precondition((error as NSError).code == 7002)
    completed = true
}
precondition(completed)

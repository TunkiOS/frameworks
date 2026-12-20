import Foundation
import BackgroundTasks

let scheduler = BGTaskScheduler.shared
let request = BGProcessingTaskRequest(identifier: "test")
request.requiresExternalPower = true
precondition(request.identifier == "test")
precondition(request.requiresExternalPower)
precondition(scheduler.registerForTask(withIdentifier: "test", using: nil) { _ in
    preconditionFailure("Unexpected background launch")
})
try scheduler.submitTaskRequest(request)
var completed = false
scheduler.getPendingTaskRequests { requests in
    precondition(requests.isEmpty)
    completed = true
}
precondition(completed)
let copy = request.copy() as! BGProcessingTaskRequest
precondition(copy !== request && copy.identifier == request.identifier && copy.requiresExternalPower)
copy.requiresExternalPower = false
precondition(request.requiresExternalPower)

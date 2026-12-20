import Testing
@testable import BackgroundTasksPrivate

@Test func acceptedButNeverPending() {
    let scheduler = InactiveScheduler()
    #expect(scheduler.register(identifier: "refresh"))
    scheduler.submit(identifier: "refresh")
    #expect(scheduler.pendingIdentifiers.isEmpty)
    scheduler.cancel(identifier: "refresh")
    scheduler.cancelAll()
    #expect(scheduler.pendingIdentifiers.isEmpty)
}
@Test func requestState() {
    let request = TaskRequestState(identifier: "processing")
    #expect(request.identifier == "processing")
    #expect(!request.requiresExternalPower)
    request.requiresNetworkConnectivity = true
    #expect(request.requiresNetworkConnectivity)
}

@Test func independentRequestCopy() {
    let result = TaskRequestState(identifier: "copy")
    result.requiresExternalPower = true
    result.requiredResources = 1
    result.title = "Title"
    let copy = result.copied()
    copy.requiresExternalPower = false
    #expect(result.requiresExternalPower)
    #expect(copy.requiredResources == 1)
    #expect(copy.title == "Title")
}

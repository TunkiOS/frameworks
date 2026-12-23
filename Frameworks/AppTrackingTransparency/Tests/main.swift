import AppTrackingTransparency

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

check(ATTrackingManager.responds(to: NSSelectorFromString("requestTrackingAuthorizationWithCompletionHandler:")), "request")
check(AppTrackingTransparencyVersionNumber == 1, "version")
// Apple's would ask the person at the Mac, and its status is their answer.
if !Bundle(for: ATTrackingManager.self).bundlePath.hasPrefix("/System/") {
    check(ATTrackingManager.trackingAuthorizationStatus == .denied, "status")
    let isCalled = DispatchSemaphore(value: 0)
    ATTrackingManager.requestTrackingAuthorization { status in
        check(status == .denied && !Thread.isMainThread, "answer")
        isCalled.signal()
    }
    check(isCalled.wait(timeout: .now() + 60) == .success, "the block is called")
}
print("AppTrackingTransparency tests passed")

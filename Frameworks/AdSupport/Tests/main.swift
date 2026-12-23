import AdSupport

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

let manager = ASIdentifierManager.shared()
// Apple's answers the same on macOS 27.0 to a program that wasn't allowed to track.
check(manager.advertisingIdentifier.uuidString == "00000000-0000-0000-0000-000000000000", "identifier")
check(manager.value(forKey: "advertisingTrackingEnabled") as? Bool == false, "tracking")
check(manager.responds(to: NSSelectorFromString("isAdvertisingTrackingEnabled")), "getter")
print("AdSupport tests passed")

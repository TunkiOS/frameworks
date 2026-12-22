import CallKit
import Foundation

// Calls within a program, against a build of this framework. macOS only has the first test's class.

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }

func configuration() {
    let configuration = CXProviderConfiguration()
    check(configuration.maximumCallGroups == 2 && configuration.maximumCallsPerCallGroup == 5 && configuration.includesCallsInRecents, "the defaults")
    check(!configuration.supportsVideo && configuration.supportedHandleTypes.isEmpty && configuration.ringtoneSound == nil, "with nothing else")
    configuration.ringtoneSound = "a"
    let copy = configuration.copy() as! CXProviderConfiguration
    configuration.ringtoneSound = "b"
    check(copy.ringtoneSound == "a" && copy != configuration && copy.maximumCallGroups == 2, "a copy")
}

#if targetEnvironment(macCatalyst)
/// Runs the main queue until the condition holds.
func wait(_ what: String, line: UInt = #line, until condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 20)
    while !condition(), end.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(condition(), what, line: line)
}

let handle = CXHandle(type: .phoneNumber, value: "5")

func actions() {
    check(handle == CXHandle(type: .phoneNumber, value: "5") && handle != CXHandle(type: .generic, value: "5"), "handles")
    let start = CXStartCallAction(call: UUID(), handle: handle)
    start.isVideo = true
    check(abs(start.timeoutDate.timeIntervalSinceNow - 600) < 5 && !start.isComplete, "a new action")
    start.fulfill()
    check(!start.isComplete, "no provider has it")
    let copy = start.copy() as! CXStartCallAction
    check(copy.uuid == start.uuid && copy != start && copy.handle == handle && copy.isVideo && copy.callUUID == start.callUUID, "a copy")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: start, requiringSecureCoding: true)
    let archived = try! NSKeyedUnarchiver.unarchivedObject(ofClass: CXStartCallAction.self, from: data)!
    check(archived.uuid == start.uuid && archived.handle == handle && archived.isVideo, "an archived one")

    let transaction = CXTransaction(action: start)
    transaction.addAction(CXPlayDTMFCallAction(call: UUID(), digits: "1", type: .singleTone))
    check(transaction.actions.count == 2 && !transaction.isComplete && CXTransaction().isComplete, "transactions")
}

final class App: NSObject, CXProviderDelegate, CXCallObserverDelegate {
    var log: [String] = []
    var kept: CXAction?
    func providerDidReset(_ provider: CXProvider) {}
    func providerDidBegin(_ provider: CXProvider) { log.append("begin") }
    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        check(Thread.isMainThread && !provider.pendingTransactions.isEmpty, "a pending action")
        log.append("start \(action.handle.value)")
        if action.handle.value == "bad" { action.fail() } else { action.fulfill() }
    }
    func provider(_ provider: CXProvider, perform action: CXSetHeldCallAction) {
        log.append("hold \(action.isOnHold)")
        kept = action
    }
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        log.append("end")
        action.fulfill()
    }
    func callObserver(_ callObserver: CXCallObserver, callChanged call: CXCall) {
        log.append("call\(call.isOutgoing ? " out" : "")\(call.isOnHold ? " held" : "")\(call.hasConnected ? " connected" : "")\(call.hasEnded ? " ended" : "")")
    }
}

func calls() {
    let app = App(), controller = CXCallController(), call = UUID()
    func request(_ action: CXAction...) -> Int? {
        var answer: Int??
        controller.requestTransaction(with: action) { answer = .some(($0 as NSError?)?.code) }
        wait("an answer") { answer != nil }
        return answer!
    }
    check(request(CXStartCallAction(call: call, handle: handle)) == CXErrorCodeRequestTransactionError.unknownCallProvider.rawValue, "no provider")

    let provider = CXProvider(configuration: CXProviderConfiguration())
    provider.setDelegate(app, queue: nil)
    wait("the beginning") { app.log == ["begin"] }
    controller.callObserver.setDelegate(app, queue: nil)
    check(request() == CXErrorCodeRequestTransactionError.emptyTransaction.rawValue, "nothing to do")
    check(request(CXEndCallAction(call: call)) == CXErrorCodeRequestTransactionError.unknownCallUUID.rawValue, "no such call")
    check(request(CXAction()) == CXErrorCodeRequestTransactionError.invalidAction.rawValue, "an action of nothing")

    app.log = []
    check(request(CXStartCallAction(call: call, handle: handle)) == nil, "a call")
    wait("the call") { Set(app.log) == ["start 5", "call out"] && provider.pendingTransactions.isEmpty }
    check(controller.callObserver.calls.map(\.uuid) == [call], "the observer's calls")
    provider.reportOutgoingCall(with: call, connectedAt: nil)
    wait("a connection") { app.log.last == "call out connected" }

    check(request(CXSetHeldCallAction(call: call, onHold: true)) == nil, "holding")
    wait("the action") { app.log.last == "hold true" }
    check(provider.pendingCallActions(of: CXSetHeldCallAction.self, withCall: call).count == 1 && !app.kept!.isComplete, "it is pending")
    app.kept!.fulfill()
    wait("it is held") { app.log.last == "call out held connected" }
    check(app.kept!.isComplete && provider.pendingTransactions.isEmpty, "it is done")

    check(request(CXSetMutedCallAction(call: call, muted: true)) == nil, "an action the delegate has no method for")
    wait("it fails") { provider.pendingTransactions.isEmpty }
    check(request(CXEndCallAction(call: call)) == nil, "the end")
    wait("the end") { app.log.last == "call out held connected ended" }
    check(controller.callObserver.calls.isEmpty, "no calls")

    check(request(CXStartCallAction(call: call, handle: CXHandle(type: .generic, value: "bad"))) == nil, "a call that fails")
    wait("it ended") { app.log.last == "call out ended" }
    check(request(CXStartCallAction(call: call, handle: handle)) == nil, "one more")
    provider.reportCall(with: call, endedAt: nil, reason: .remoteEnded)
    wait("it ended") { app.log.last == "call out ended" && controller.callObserver.calls.isEmpty }

    var refused: Int?
    provider.reportNewIncomingCall(with: UUID(), update: CXCallUpdate()) { refused = ($0 as NSError?)?.code }
    wait("an incoming call") { refused == CXErrorCodeIncomingCallError.unentitled.rawValue }
    provider.invalidate()
    check(request(CXStartCallAction(call: call, handle: handle)) == CXErrorCodeRequestTransactionError.unknownCallProvider.rawValue, "it is invalid")
}

func directory() {
    var code: Int?
    CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: "a") { code = ($0 as NSError?)?.code }
    wait("no extension") { code == CXErrorCodeCallDirectoryManagerError.noExtensionFound.rawValue }
}

for test in [configuration, actions, calls, directory] { test() }
#else
configuration()
#endif
print("CallKit tests passed")

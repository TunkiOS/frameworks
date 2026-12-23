import Foundation
import QuartzCore

/// Contexts are found by id, hosts keep what they are given, and a package loads empty.
func runContextTests() {
    let context = CAContext.remoteContext(options: ["name": "test"])
    check(context.contextId != 0 && context.isValid, "a context has an id")
    check(context.options?["name"] as? String == "test", "and its options")
    check(CAContext.context(id: context.contextId) === context, "it is found by its id")
    check(CAContext.allContexts().contains { $0 === context }, "and listed")
    check(CAContext.context(id: context.contextId &+ 1) == nil || context.contextId &+ 1 == 0, "other ids find none")
    check(context.colorSpace != nil && !context.isSecure && context.level == 0 && context.eventMask == 0, "context defaults")

    let root = CALayer()
    context.layer = root
    check(context.layer === root, "the root layer is kept")
    context.invalidate()
    check(context.layer == nil && CAContext.context(id: context.contextId) === context, "invalidating drops the layer and leaves the context listed")
    context.isSecure = true
    context.level = 3
    context.eventMask = 7
    check(context.isSecure && context.level == 3 && context.eventMask == 7, "settings are kept")
    let other = CAContext.remoteContext(options: nil)
    check(other.contextId != context.contextId, "ids differ")

    check(CAContext(remoteOptions: ["name": "own"]).options?["name"] as? String == "own", "a context made with its initializer")

    let host = CALayerHost()
    check(host.contextId == 0 && !host.inheritsSecurity && host.hostedContextGravity == nil, "host defaults")
    host.contextId = context.contextId
    host.preservesFlip = true
    host.hostedContextGravity = "center"
    let copy = host.presentation() ?? host
    check(copy.contextId == context.contextId && copy.preservesFlip && copy.hostedContextGravity == "center", "a copy keeps the host's settings")

    let package = try? CAPackage.package(data: Data(), type: .archive, options: nil)
    check(package?.rootLayer != nil && package?.rootLayer?.sublayers == nil, "a package has an empty root layer")
    check(package?.isGeometryFlipped == false && package?.publishedObject(withName: "x") == nil, "and publishes nothing")
}

/// Members no header declares, as macOS 27.0 has them.
func runTransactionHandlerTests() {
    typealias Adder = @convention(c) (AnyClass, Selector, (@convention(block) () -> Void)?, Int32) -> Bool
    let selector = NSSelectorFromString("addCommitHandler:forPhase:")
    let imp = (CATransaction.self as AnyObject).method(for: selector)
    let call = unsafeBitCast(imp, to: Adder.self)
    var log: [Int] = []
    let last = DispatchSemaphore(value: 0)
    func add(_ number: Int, _ phase: Int32) -> Bool { call(CATransaction.self, selector, { log.append(number) }, phase) }

    CATransaction.begin()
    for phase in 0..<5 { check(add(phase, Int32(phase)), "a handler is added") }
    check(call(CATransaction.self, selector, {
        check(!Thread.isMainThread, "the last phase comes on another thread")
        last.signal()
    }, 5), "a handler for the last phase")
    check(!add(9, 6) && !call(CATransaction.self, selector, nil, 0), "no such phase, and no block")
    CATransaction.begin()
    check(add(10, 0), "a handler of an inner transaction")
    CATransaction.commit()
    check(log.isEmpty, "the outermost transaction calls the handlers")
    CATransaction.commit()
    check(log == [4, 0, 10, 3, 1, 2], "the order of the phases: \(log)")
    check(last.wait(timeout: .now() + 5) == .success, "the last phase comes")

    log = []
    CATransaction.begin()
    _ = call(CATransaction.self, selector, {
        log.append(0)
        _ = add(1, 1)
        _ = add(4, 4)
    }, 0)
    CATransaction.commit()
    check(log == [0, 1], "a handler for a later phase is called, and one for an earlier phase waits")
    CATransaction.begin()
    CATransaction.commit()
    check(log == [0, 1, 4], "until the next commit")

    // The completion block waits for the items.
    // The system's framework may be loaded too, so the class is looked for in the one CATransaction is in.
    var image = Dl_info()
    dladdr(Unmanaged.passUnretained(CATransaction.self as AnyObject).toOpaque(), &image)
    let symbol = dlsym(dlopen(image.dli_fname, RTLD_NOW | RTLD_NOLOAD), "OBJC_CLASS_$_CATransactionCompletionItem")!
    let Item = Unmanaged<AnyObject>.fromOpaque(symbol).takeUnretainedValue() as! NSObject.Type
    var done = false
    func turn() { RunLoop.main.run(until: Date() + 0.05) }
    CATransaction.begin()
    CATransaction.setCompletionBlock { done = true }
    let made = (Item as AnyObject).perform(NSSelectorFromString("completionItem"))!.takeUnretainedValue() as! NSObject, other = Item.init()
    CATransaction.commit()
    turn()
    let invalidate = NSSelectorFromString("invalidate")
    made.perform(invalidate)
    made.perform(invalidate)
    turn()
    check(!done, "one item still holds the block")
    other.perform(invalidate)
    turn()
    check(done, "no item holds it")
}

import Darwin
import Foundation
import QuartzCore

// The display-link and animation tests measure short intervals on the run loop.
// Request precise timer delivery, including on headless runners.
let timingActivity = ProcessInfo.processInfo.beginActivity(
    options: [.userInitiated, .latencyCritical], reason: "QuartzCore timing tests")

nonisolated(unsafe) var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    if !condition() { print("FAIL line \(line): \(message)"); failures += 1 }
}

// A runner may start children with Darwin background scheduling, which delays timers.
check(setpriority(PRIO_DARWIN_PROCESS, 0, 0) == 0, "normal scheduling priority for timing tests")

runLayerTests()
runConstantTests()
runPrivateNameTests()

runRenderTests()
runContentOrientationTests()
runContentCenterTests()
runLowTextTests()
runRenderEffectTests()
runCornerCurveTests()
runBackdropTests()
runConstraintTests()
runArchiveTests()
runOpenGLLayerTests()
runImplicitAnimationTests()
runSpecialLayerTests()
runLayerAnimationTests()
runAnimationLifecycleTests()
runDisplayLinkTests()
runLayerCompositorTests()
runMetalDisplayLinkTests()
runMetalDrawableTests()
runMetalPresentTests()
runImageQueueTests()
runContextTests()
runStateTests()
runPresentationModifierTests()
runFrameRateRangeTests()
runInstanceVariableOffsetTests()

// Transactions nest, carry settings, and run their completion block on commit.
check(CATransaction.animationDuration() == 0.25 && !CATransaction.disableActions(), "defaults: a quarter second, actions on")

CATransaction.begin()
CATransaction.setAnimationDuration(2)
CATransaction.setDisableActions(true)
CATransaction.setValue("x", forKey: "mine")
check(CATransaction.animationDuration() == 2 && CATransaction.disableActions(), "settings read back")
check(CATransaction.value(forKey: "mine") as? String == "x", "values read back")

CATransaction.begin()
check(CATransaction.animationDuration() == 0.25 && !CATransaction.disableActions(), "an inner transaction starts from the defaults")
CATransaction.setAnimationDuration(1)
CATransaction.commit()
check(CATransaction.animationDuration() == 2, "committing the inner one restores the outer settings")

var done = 0
CATransaction.setCompletionBlock { done += 1 }
check(done == 0, "the completion block waits for commit")
CATransaction.commit()
check(CATransaction.animationDuration() == 0.25, "settings are gone after commit")
CATransaction.commit()

runAnimationTests()
runStackedAnimationTests()
runTransactionHandlerTests()

let finished = DispatchSemaphore(value: 0)
DispatchQueue.main.async {
    check(done == 1, "the completion block ran once after commit")
    CATransaction.setCompletionBlock { done += 10; finished.signal() }
    DispatchQueue.main.async { DispatchQueue.main.async {
        check(done == 11, "an implicit transaction's block runs after the turn")
        checkTransactionHolds {
            checkRealTimeAnimations {
                if failures == 0 { print("ok") }
                ProcessInfo.processInfo.endActivity(timingActivity)
                exit(failures == 0 ? 0 : 1)
            }
        }
    } }
}
dispatchMain()

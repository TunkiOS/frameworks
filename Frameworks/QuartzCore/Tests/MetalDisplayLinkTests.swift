import Foundation
import Metal
import QuartzCore

private final class Receiver: NSObject, CAMetalDisplayLinkDelegate {
    var updates = 0
    var gap: [CFTimeInterval] = []
    func metalDisplayLink(_ link: CAMetalDisplayLink, needsUpdate update: CAMetalDisplayLink.Update) {
        updates += 1
        gap.append(update.targetPresentationTimestamp - update.targetTimestamp)
        update.drawable.present()
    }
}

/// A Metal display link gives its delegate a drawable each frame while added and not paused.
func runMetalDisplayLinkTests() {
    guard let device = MTLCreateSystemDefaultDevice() else { return }
    let layer = CAMetalLayer()
    layer.device = device
    layer.drawableSize = CGSize(width: 8, height: 8)
    layer.displaySyncEnabled = false
    let receiver = Receiver()
    let link = CAMetalDisplayLink(metalLayer: layer)
    link.delegate = receiver
    check(link.preferredFrameLatency == 2 && !link.isPaused, "link defaults")
    link.preferredFrameLatency = 0
    check(link.preferredFrameLatency == 1, "the latency is at least a frame")
    link.preferredFrameLatency = 3

    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(receiver.updates == 0, "nothing is called before the link is added")
    link.add(to: .main, forMode: .common)
    let frames = measureTimerCalls(rate: 60, seconds: 0.4)
    check(frames > 0 && receiver.updates >= max(1, min(10, frames - 2)),
          "frames are delivered: got \(receiver.updates) updates, reference got \(frames)")
    check(receiver.gap.allSatisfy { abs($0 - 2.0 / 60) < 1e-6 }, "the presentation is the latency less one frames after the frame is due")

    link.isPaused = true
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    let held = receiver.updates
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
    check(receiver.updates == held, "a paused link delivers nothing")
    link.isPaused = false
    link.invalidate()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
    check(receiver.updates == held, "an invalidated link delivers nothing")
}

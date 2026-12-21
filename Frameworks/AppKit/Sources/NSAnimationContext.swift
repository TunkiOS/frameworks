#if os(macOS)
import Foundation
import QuartzCore

/// The settings a group starts with, saved while it is open.
private struct GroupSettings {
    var duration: TimeInterval
    var timing: CAMediaTimingFunction?
    var completion: (() -> Void)?
    var implicit: Bool
}

private let contextKey = "NSAnimationContextCurrent"

@objc @implementation
extension NSAnimationContext {
    private var groupDuration: TimeInterval = 0.25
    private var groupTiming: CAMediaTimingFunction?
    private var groupCompletion: (() -> Void)?
    private var groupImplicit = false
    @nonobjc private var saved: [GroupSettings] = []

    /// QUIRK: outside any group and inside one, the current context is the same object; its settings are saved and restored around each group. Observed on macOS 27.0.1, pinned by AnimationTests.
    @objc(currentContext) class var current: NSAnimationContext {
        let dictionary = Thread.current.threadDictionary
        if let context = dictionary[contextKey] as? NSAnimationContext { return context }
        let context = NSAnimationContext()
        dictionary[contextKey] = context
        return context
    }

    @objc class func beginGrouping() {
        let context = current
        context.saved.append(GroupSettings(duration: context.groupDuration, timing: context.groupTiming,
                                           completion: context.groupCompletion, implicit: context.groupImplicit))
        context.groupCompletion = nil
    }

    /// QUIRK: the completion handler does not run before endGrouping returns, but on a later turn of the main run loop; observed on macOS 27.0.1, pinned by AnimationTests.
    @objc class func endGrouping() {
        let context = current
        guard let previous = context.saved.popLast() else { return }
        if let completion = context.groupCompletion {
            DispatchQueue.main.async { completion() }
        }
        context.groupDuration = previous.duration
        context.groupTiming = previous.timing
        context.groupCompletion = previous.completion
        context.groupImplicit = previous.implicit
    }

    @objc(runAnimationGroup:completionHandler:)
    class func runAnimationGroup(_ changes: (NSAnimationContext) -> Void, completionHandler: (() -> Void)?) {
        beginGrouping()
        let context = current
        context.completionHandler = completionHandler
        changes(context)
        endGrouping()
    }

    @objc(runAnimationGroup:) class func runAnimationGroup(_ changes: (NSAnimationContext) -> Void) {
        runAnimationGroup(changes, completionHandler: nil)
    }

    @objc var duration: TimeInterval {
        get { groupDuration }
        set { groupDuration = newValue }
    }

    @objc var timingFunction: CAMediaTimingFunction? {
        get { groupTiming }
        set { groupTiming = newValue }
    }

    @objc var completionHandler: (() -> Void)? {
        get { groupCompletion }
        set { groupCompletion = newValue }
    }

    @objc var allowsImplicitAnimation: Bool {
        get { groupImplicit }
        set { groupImplicit = newValue }
    }
}
#endif

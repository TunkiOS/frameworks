import UIKit
import Symbols

/// UIImageView's Objective-C symbol effect methods, which Swift sees with two
/// underscores, as the system's UIKit on Mac Catalyst 27.0 behaves: effects
/// stay until removed and end unfinished, with a context for the handler, and
/// share one list with the effects the Swift methods add.
@MainActor
func runImageViewSymbolEffectTests() {
    guard let star = UIImage(systemName: "star"), let heart = UIImage(systemName: "heart") else {
        check(false, "the symbols resolve")
        return
    }
    let view = UIImageView(image: star)
    let options = __NSSymbolEffectOptions()
    var log: [String] = []
    func record(_ tag: String) -> (__UISymbolEffectCompletionContext) -> Void {
        { context in
            let sender = context.sender as AnyObject? === view
            let kind = context.effect.map { NSStringFromClass(type(of: $0)) } ?? "none"
            log.append("\(tag) \(context.isFinished) \(sender) \(kind) \(context.contentTransition == nil)")
        }
    }
    func turns(_ count: Int) {
        for _ in 0..<count { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    }

    // Removing an indefinite effect: the removal's handler, then the effect's.
    let pulse = __NSSymbolPulseEffect()
    var context: __UISymbolEffectCompletionContext?
    view.__add(pulse, options: options, animated: true) { context = $0; log.append("pulse") }
    view.__removeSymbolEffect(ofType: __NSSymbolPulseEffect(), options: options, animated: true, completion: record("remove"))
    check(log.isEmpty && context == nil, "handlers wait for the main queue")
    turns(4)
    check(log == ["remove false true NSSymbolPulseEffect true", "pulse"], "the removal's handler runs first: \(log)")
    check(context?.isFinished == false, "a removed effect ends unfinished")
    check(context?.sender as AnyObject? === view, "the context names the view")
    check(context?.effect is __NSSymbolPulseEffect && context?.effect !== pulse, "and holds a copy of the effect")
    check(context?.contentTransition == nil, "and no transition")

    // A removal's handler is told the effect that was on the view, the very
    // object the ended effect's handler gets, not the one it was called with.
    var removed: __NSSymbolEffect?, ended: __NSSymbolEffect?
    let asked = __NSSymbolPulseEffect()
    view.__add(__NSSymbolPulseEffect().withByLayer(), options: options, animated: true) { ended = $0.effect }
    view.__removeSymbolEffect(ofType: asked, options: options, animated: true) { removed = $0.effect }
    turns(4)
    check(removed != nil && removed === ended, "a removal is told the effect it ended")
    check(removed !== asked, "and not the effect it was called with")

    // With nothing to remove, it is told a copy of the one it was called with.
    removed = nil
    view.__removeSymbolEffect(ofType: asked, options: options, animated: true) { removed = $0.effect }
    turns(4)
    check(removed is __NSSymbolPulseEffect && removed !== asked, "a removal with nothing to remove is told a copy of its argument")

    // A bounce stays too, and an effect of its class added later ends it.
    log = []
    view.__add(__NSSymbolBounceEffect(), options: options, animated: true, completion: record("bounce"))
    view.__add(__NSSymbolPulseEffect(), options: options, animated: true, completion: record("pulse1"))
    view.__add(__NSSymbolPulseEffect(), options: options, animated: false, completion: record("pulse2"))
    turns(4)
    check(log == ["pulse1 false true NSSymbolPulseEffect true"], "a second pulse ends the first, and a bounce stays: \(log)")

    // Removing a class that is not there still calls the removal's handler.
    log = []
    view.__removeSymbolEffect(ofType: __NSSymbolScaleEffect(), options: options, animated: true, completion: record("scale"))
    turns(4)
    check(log == ["scale false true NSSymbolScaleEffect true"], "a removal with nothing to remove is told so: \(log)")

    // Removing every effect ends each, oldest first.
    log = []
    view.__removeAllSymbolEffects()
    turns(4)
    check(log == ["bounce false true NSSymbolBounceEffect true", "pulse2 false true NSSymbolPulseEffect true"],
          "removing every effect ends them in order: \(log)")

    // The shorter forms keep effects as the full ones do.
    log = []
    view.__add(__NSSymbolVariableColorEffect())
    view.__add(__NSSymbolWiggleEffect(), options: options)
    view.__removeAllSymbolEffects(with: options, animated: false)
    turns(4)
    check(log.isEmpty, "effects added without a handler end quietly")

    // Effects added in Swift and in Objective-C are in one list: a removal
    // in either language ends the other's, unfinished.
    func swift(_ tag: String) -> UISymbolEffectCompletion {
        { context in
            var kind = "\(type(of: context.effect))"
            if let pulse = context.effect as? PulseSymbolEffect {
                kind += pulse == PulseSymbolEffect.pulse.byLayer ? " by layer" : pulse == PulseSymbolEffect.pulse ? " plain" : " other"
            }
            log.append("\(tag) \(context.isFinished) \(context.sender === view) \(kind)")
        }
    }
    log = []
    view.addSymbolEffect(.pulse.byLayer, completion: swift("swift pulse"))
    view.__removeAllSymbolEffects()
    turns(4)
    check(log == ["swift pulse false true PulseSymbolEffect by layer"], "removing every effect from Objective-C ends a Swift one: \(log)")

    log = []
    view.__add(__NSSymbolPulseEffect(), options: options, animated: true, completion: record("objc pulse"))
    view.removeAllSymbolEffects()
    turns(4)
    check(log == ["objc pulse false true NSSymbolPulseEffect true"], "removing every effect from Swift ends an Objective-C one: \(log)")

    log = []
    view.addSymbolEffect(.bounce, completion: swift("swift bounce"))
    view.__removeAllSymbolEffects()
    turns(4)
    check(log == ["swift bounce false true BounceSymbolEffect"], "a Swift bounce ends so too: \(log)")

    // A removal of the class from the other language, its handler first. The
    // Swift handlers are told their own effects: the removal the one it was
    // called with, the ended effect the one that was added.
    log = []
    view.addSymbolEffect(.pulse.byLayer, completion: swift("swift pulse"))
    view.__removeSymbolEffect(ofType: __NSSymbolPulseEffect(), options: options, animated: true, completion: record("objc remove"))
    turns(4)
    check(log == ["objc remove false true NSSymbolPulseEffect true", "swift pulse false true PulseSymbolEffect by layer"],
          "an Objective-C removal ends a Swift effect: \(log)")

    log = []
    view.__add(__NSSymbolPulseEffect().withByLayer(), options: options, animated: true, completion: record("objc pulse"))
    view.removeSymbolEffect(ofType: .pulse, completion: swift("swift remove"))
    turns(4)
    check(log == ["swift remove false true PulseSymbolEffect plain", "objc pulse false true NSSymbolPulseEffect true"],
          "a Swift removal ends an Objective-C effect: \(log)")

    // An effect of the class added from the other language ends the first,
    // and removing every effect ends the rest in the order they were added.
    log = []
    view.addSymbolEffect(.pulse.byLayer, completion: swift("swift pulse"))
    view.__add(__NSSymbolPulseEffect(), options: options, animated: true, completion: record("objc pulse"))
    turns(4)
    check(log == ["swift pulse false true PulseSymbolEffect by layer"], "an Objective-C pulse ends a Swift one: \(log)")
    log = []
    view.addSymbolEffect(.pulse, completion: swift("swift pulse"))
    turns(4)
    check(log == ["objc pulse false true NSSymbolPulseEffect true"], "a Swift pulse ends an Objective-C one: \(log)")
    log = []
    view.__add(__NSSymbolBounceEffect(), options: options, animated: true, completion: record("objc bounce"))
    view.addSymbolEffect(.variableColor, completion: swift("swift color"))
    view.__add(__NSSymbolWiggleEffect(), options: options, animated: true, completion: record("objc wiggle"))
    view.removeAllSymbolEffects()
    turns(4)
    check(log == ["swift pulse false true PulseSymbolEffect plain", "objc bounce false true NSSymbolBounceEffect true",
                  "swift color false true VariableColorSymbolEffect", "objc wiggle false true NSSymbolWiggleEffect true"],
          "effects from both languages end in the order they were added: \(log)")

    // A content transition shows the image and calls no handler.
    log = []
    view.__setSymbolImage(heart, with: __NSSymbolReplaceContentTransition(), options: options, completion: record("transition"))
    check(view.image === heart, "a content transition sets the image at once")
    turns(4)
    check(log.isEmpty, "a content transition calls no handler: \(log)")
    view.__setSymbolImage(star, with: __NSSymbolAutomaticContentTransition())
    check(view.image === star, "the short form sets the image too")
}

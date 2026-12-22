import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKAction {
    /// The engine action this action was built from, with the duration, speed and timing set on it since.
    @nonobjc final var model = ActionModel(.wait(for: .zero))
    @nonobjc final private var customTiming: SKActionTimingFunction?
    var duration: TimeInterval { get { model.duration } set { model.duration = newValue } }
    var timingMode: SKActionTimingMode {
        get { SKActionTimingMode(rawValue: model.timing.rawValue)! }
        set { model.timing = ActionTimingCode(code: newValue.rawValue) }
    }
    var timingFunction: SKActionTimingFunction { get { customTiming ?? { $0 } } set { customTiming = newValue } }
    var speed: CGFloat { get { CGFloat(model.speed) } set { model.speed = max(Double(newValue), 0) } }
    @objc(reversedAction) func reversed() -> SKAction { SKAction.wrap(model: model.reversed()) }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = type(of: self).wrap(model: model)
        copy.customTiming = customTiming
        return copy
    }
}

@objc(MixerControl) @implementation
extension SKAction {
    @objc(changeVolumeTo:duration:) class func changeVolume(to v: Float, duration: TimeInterval) -> SKAction { wrap(.changeVolume(to: v, duration: .seconds(duration))) }
    @objc(changeVolumeBy:duration:) class func changeVolume(by v: Float, duration: TimeInterval) -> SKAction { wrap(.changeVolume(by: v, duration: .seconds(duration))) }
}

@objc(NodeWithPhysicsBody) @implementation
extension SKAction {
    @objc(changeChargeTo:duration:) class func changeCharge(to v: Float, duration: TimeInterval) -> SKAction { wrap(.changeCharge(to: v, duration: .seconds(duration))) }
    @objc(changeChargeBy:duration:) class func changeCharge(by v: Float, duration: TimeInterval) -> SKAction { wrap(.changeCharge(by: v, duration: .seconds(duration))) }
    @objc(changeMassTo:duration:) class func changeMass(to v: Float, duration: TimeInterval) -> SKAction { wrap(.changeMass(to: v, duration: .seconds(duration))) }
    @objc(changeMassBy:duration:) class func changeMass(by v: Float, duration: TimeInterval) -> SKAction { wrap(.changeMass(by: v, duration: .seconds(duration))) }
    @objc(applyForce:duration:) class func applyForce(_ force: CGVector, duration: TimeInterval) -> SKAction { wrap(.applyForce(force.vector, duration: .seconds(duration))) }
    @objc(applyForce:atPoint:duration:) class func applyForce(_ force: CGVector, at point: CGPoint, duration: TimeInterval) -> SKAction { wrap(.applyForce(force.vector, at: point.vector, duration: .seconds(duration))) }
    @objc(applyTorque:duration:) class func applyTorque(_ torque: CGFloat, duration: TimeInterval) -> SKAction { wrap(.applyTorque(PhysicsUnits.engineAngular(Float(torque)), duration: .seconds(duration))) }
    @objc(applyImpulse:duration:) class func applyImpulse(_ impulse: CGVector, duration: TimeInterval) -> SKAction { wrap(.applyImpulse(impulse.vector, duration: .seconds(duration))) }
    @objc(applyImpulse:atPoint:duration:) class func applyImpulse(_ impulse: CGVector, at point: CGPoint, duration: TimeInterval) -> SKAction { wrap(.applyImpulse(impulse.vector, at: point.vector, duration: .seconds(duration))) }
    @objc(applyAngularImpulse:duration:) class func applyAngularImpulse(_ impulse: CGFloat, duration: TimeInterval) -> SKAction { wrap(.applyAngularImpulse(PhysicsUnits.engineAngular(Float(impulse)), duration: .seconds(duration))) }
}

@objc(PlaybackControl) @implementation
extension SKAction {
    @objc(play) class func play() -> SKAction { wrap(.play()) }
    @objc(pause) class func pause() -> SKAction { wrap(.pause()) }
    @objc(stop) class func stop() -> SKAction { wrap(.stop()) }
    @objc(changePlaybackRateTo:duration:) class func changePlaybackRate(to v: Float, duration: TimeInterval) -> SKAction { wrap(.changePlaybackRate(to: v, duration: .seconds(duration))) }
    @objc(changePlaybackRateBy:duration:) class func changePlaybackRate(by v: Float, duration: TimeInterval) -> SKAction { wrap(.changePlaybackRate(by: v, duration: .seconds(duration))) }
}

@objc(SKActions) @implementation
extension SKAction {
    @objc(moveBy:duration:) class func move(by delta: CGVector, duration: TimeInterval) -> SKAction { wrap(.move(by: delta.vector, duration: .seconds(duration))) }
    @objc(moveByX:y:duration:) class func moveBy(x deltaX: CGFloat, y deltaY: CGFloat, duration: TimeInterval) -> SKAction { wrap(.move(by: Vector2(Float(deltaX), Float(deltaY)), duration: .seconds(duration))) }
    @objc(moveTo:duration:) class func move(to location: CGPoint, duration: TimeInterval) -> SKAction { wrap(.move(to: location.vector, duration: .seconds(duration))) }
    @objc(moveToX:duration:) class func moveTo(x: CGFloat, duration: TimeInterval) -> SKAction { wrap(.moveTo(x: Float(x), duration: .seconds(duration))) }
    @objc(moveToY:duration:) class func moveTo(y: CGFloat, duration: TimeInterval) -> SKAction { wrap(.moveTo(y: Float(y), duration: .seconds(duration))) }
    @objc(rotateByAngle:duration:) class func rotate(byAngle radians: CGFloat, duration: TimeInterval) -> SKAction { wrap(.rotate(by: Float(radians), duration: .seconds(duration))) }
    @objc(rotateToAngle:duration:) class func rotate(toAngle radians: CGFloat, duration: TimeInterval) -> SKAction { wrap(.rotate(to: Float(radians), duration: .seconds(duration))) }
    @objc(rotateToAngle:duration:shortestUnitArc:) class func rotate(toAngle radians: CGFloat, duration: TimeInterval, shortestUnitArc: Bool) -> SKAction { wrap(.rotate(to: Float(radians), duration: .seconds(duration), shortestUnitArc: shortestUnitArc)) }
    @objc(resizeByWidth:height:duration:) class func resize(byWidth width: CGFloat, height: CGFloat, duration: TimeInterval) -> SKAction { wrap(.resize(by: Vector2(Float(width), Float(height)), duration: .seconds(duration))) }
    @objc(resizeToWidth:height:duration:) class func resize(toWidth width: CGFloat, height: CGFloat, duration: TimeInterval) -> SKAction { wrap(.resize(to: Vector2(Float(width), Float(height)), duration: .seconds(duration))) }
    @objc(resizeToWidth:duration:) class func resize(toWidth width: CGFloat, duration: TimeInterval) -> SKAction { wrap(.resizeTo(width: Float(width), duration: .seconds(duration))) }
    @objc(resizeToHeight:duration:) class func resize(toHeight height: CGFloat, duration: TimeInterval) -> SKAction { wrap(.resizeTo(height: Float(height), duration: .seconds(duration))) }
    @objc(scaleBy:duration:) class func scale(by scale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scale(by: Float(scale), duration: .seconds(duration))) }
    @objc(scaleXBy:y:duration:) class func scaleX(by xScale: CGFloat, y yScale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scale(by: Vector2(Float(xScale), Float(yScale)), duration: .seconds(duration))) }
    @objc(scaleTo:duration:) class func scale(to scale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scale(to: Float(scale), duration: .seconds(duration))) }
    @objc(scaleXTo:y:duration:) class func scaleX(to xScale: CGFloat, y yScale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scale(to: Vector2(Float(xScale), Float(yScale)), duration: .seconds(duration))) }
    @objc(scaleXTo:duration:) class func scaleX(to scale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scaleTo(x: Float(scale), duration: .seconds(duration))) }
    @objc(scaleYTo:duration:) class func scaleY(to scale: CGFloat, duration: TimeInterval) -> SKAction { wrap(.scaleTo(y: Float(scale), duration: .seconds(duration))) }
    @objc(scaleToSize:duration:) class func scale(to size: CGSize, duration: TimeInterval) -> SKAction { wrap(.scale(toSize: size.vector, duration: .seconds(duration))) }
    @objc(sequence:) class func sequence(_ actions: [SKAction]) -> SKAction { wrap(model: ActionModel(.sequence(actions.map(\.engineAction)), retimable: false)) }
    @objc(group:) class func group(_ actions: [SKAction]) -> SKAction { wrap(model: ActionModel(.group(actions.map(\.engineAction)), retimable: false)) }
    @objc(repeatAction:count:) class func `repeat`(_ action: SKAction, count: UInt) -> SKAction { wrap(model: ActionModel(.repeat(action.engineAction, count: Int(count)), retimable: false)) }
    @objc(repeatActionForever:) class func repeatForever(_ action: SKAction) -> SKAction { wrap(model: ActionModel(.repeatForever(action.engineAction), retimable: false)) }
    @objc(fadeInWithDuration:) class func fadeIn(withDuration duration: TimeInterval) -> SKAction { wrap(.fadeIn(duration: .seconds(duration))) }
    @objc(fadeOutWithDuration:) class func fadeOut(withDuration duration: TimeInterval) -> SKAction { wrap(.fadeOut(duration: .seconds(duration))) }
    @objc(fadeAlphaBy:duration:) class func fadeAlpha(by factor: CGFloat, duration: TimeInterval) -> SKAction { wrap(.fadeAlpha(by: Float(factor), duration: .seconds(duration))) }
    @objc(fadeAlphaTo:duration:) class func fadeAlpha(to alpha: CGFloat, duration: TimeInterval) -> SKAction { wrap(.fadeAlpha(to: Float(alpha), duration: .seconds(duration))) }
    @objc(hide) class func hide() -> SKAction { wrap(.hide) }
    @objc(unhide) class func unhide() -> SKAction { wrap(.unhide) }
    @objc(setTexture:) class func setTexture(_ texture: SKTexture) -> SKAction { wrap(.setTexture(texture.engineTexture)) }
    @objc(setNormalTexture:) class func setNormalTexture(_ texture: SKTexture) -> SKAction { wrap(.setNormalTexture(texture.engineTexture)) }
    @objc(setTexture:resize:) class func setTexture(_ texture: SKTexture, resize: Bool) -> SKAction { wrap(.setTexture(texture.engineTexture, resize: resize)) }
    @objc(setNormalTexture:resize:) class func setNormalTexture(_ texture: SKTexture, resize: Bool) -> SKAction { wrap(.setNormalTexture(texture.engineTexture, resize: resize)) }
    @objc(animateWithTextures:timePerFrame:) class func animate(with textures: [SKTexture], timePerFrame sec: TimeInterval) -> SKAction { wrap(.animate(with: SKAction.engineTextures(textures), timePerFrame: .seconds(sec))) }
    @objc(animateWithNormalTextures:timePerFrame:) class func animate(withNormalTextures textures: [SKTexture], timePerFrame sec: TimeInterval) -> SKAction { wrap(.animate(withNormalTextures: SKAction.engineTextures(textures), timePerFrame: .seconds(sec))) }
    @objc(animateWithTextures:timePerFrame:resize:restore:) class func animate(with textures: [SKTexture], timePerFrame sec: TimeInterval, resize: Bool, restore: Bool) -> SKAction { wrap(.animate(with: SKAction.engineTextures(textures), timePerFrame: .seconds(sec), resize: resize, restore: restore)) }
    @objc(animateWithNormalTextures:timePerFrame:resize:restore:) class func animate(withNormalTextures textures: [SKTexture], timePerFrame sec: TimeInterval, resize: Bool, restore: Bool) -> SKAction { wrap(.animate(withNormalTextures: SKAction.engineTextures(textures), timePerFrame: .seconds(sec), resize: resize, restore: restore)) }
    @objc(playSoundFileNamed:waitForCompletion:) class func playSoundFileNamed(_ soundFile: String, waitForCompletion wait: Bool) -> SKAction {
        wrap(.wait(for: ActionModel.duration(wait ? soundLength(named: soundFile) : 0)))
    }
    @objc(colorizeWithColor:colorBlendFactor:duration:) class func colorize(with color: SKColor, colorBlendFactor: CGFloat, duration: TimeInterval) -> SKAction { wrap(.colorize(with: color.engine, blendFactor: Float(colorBlendFactor), duration: .seconds(duration))) }
    @objc(colorizeWithColorBlendFactor:duration:) class func colorize(withColorBlendFactor colorBlendFactor: CGFloat, duration sec: TimeInterval) -> SKAction { wrap(.colorize(withBlendFactor: Float(colorBlendFactor), duration: .seconds(sec))) }
    @objc(falloffTo:duration:) class func falloff(to falloff: Float, duration: TimeInterval) -> SKAction { wrap(.falloff(to: falloff, duration: .seconds(duration))) }
    @objc(falloffBy:duration:) class func falloff(by falloff: Float, duration: TimeInterval) -> SKAction { wrap(.falloff(by: falloff, duration: .seconds(duration))) }
    @objc(followPath:duration:) class func follow(_ path: CGPath, duration: TimeInterval) -> SKAction { wrap(.follow(SKAction.path(path), duration: .seconds(duration))) }
    @objc(followPath:asOffset:orientToPath:duration:) class func follow(_ path: CGPath, asOffset offset: Bool, orientToPath orient: Bool, duration: TimeInterval) -> SKAction { wrap(.follow(SKAction.path(path), asOffset: offset, orientToPath: orient, duration: .seconds(duration))) }
    @objc(followPath:speed:) class func follow(_ path: CGPath, speed: CGFloat) -> SKAction { wrap(.follow(SKAction.path(path), speed: Float(speed))) }
    @objc(followPath:asOffset:orientToPath:speed:) class func follow(_ path: CGPath, asOffset offset: Bool, orientToPath orient: Bool, speed: CGFloat) -> SKAction { wrap(.follow(SKAction.path(path), asOffset: offset, orientToPath: orient, speed: Float(speed))) }
    @objc(speedBy:duration:) class func speed(by speed: CGFloat, duration: TimeInterval) -> SKAction { wrap(.changeSpeed(by: Float(speed), duration: .seconds(duration))) }
    @objc(speedTo:duration:) class func speed(to speed: CGFloat, duration: TimeInterval) -> SKAction { wrap(.changeSpeed(to: Float(speed), duration: .seconds(duration))) }
    @objc(reachTo:rootNode:duration:) class func reach(to position: CGPoint, rootNode root: SKNode, duration: TimeInterval) -> SKAction { wrap(.reach(to: position.vector, rootNode: root.engineNode, duration: .seconds(duration))) }
    @objc(reachTo:rootNode:velocity:) class func reach(to position: CGPoint, rootNode root: SKNode, velocity: CGFloat) -> SKAction { MainActor.assumeIsolated { wrap(.reach(to: position.vector, rootNode: root.engineNode, velocity: Float(velocity))) } }
    @objc(reachToNode:rootNode:duration:) class func reach(to node: SKNode, rootNode root: SKNode, duration sec: TimeInterval) -> SKAction { wrap(.reach(to: node.engineNode, rootNode: root.engineNode, duration: .seconds(sec))) }
    @objc(reachToNode:rootNode:velocity:) class func reach(to node: SKNode, rootNode root: SKNode, velocity: CGFloat) -> SKAction { MainActor.assumeIsolated { wrap(.reach(to: node.engineNode, rootNode: root.engineNode, velocity: Float(velocity))) } }
    @objc(strengthTo:duration:) class func strength(to strength: Float, duration: TimeInterval) -> SKAction { wrap(.strength(to: strength, duration: .seconds(duration))) }
    @objc(strengthBy:duration:) class func strength(by strength: Float, duration: TimeInterval) -> SKAction { wrap(.strength(by: strength, duration: .seconds(duration))) }
    @objc(waitForDuration:) class func wait(forDuration duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(waitForDuration:withRange:) class func wait(forDuration duration: TimeInterval, withRange durationRange: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration), withRange: .seconds(durationRange))) }
    @objc(removeFromParent) class func removeFromParent() -> SKAction { wrap(.removeFromParent()) }
    @objc(performSelector:onTarget:) class func perform(_ selector: Selector, onTarget target: Any) -> SKAction {
        nonisolated(unsafe) let receiver = target as AnyObject
        return wrap(.run { _ in _ = receiver.perform(selector) })
    }
    @objc(runBlock:) class func run(_ block: @escaping () -> Void) -> SKAction {
        nonisolated(unsafe) let work = block
        return wrap(.run { _ in work() })
    }
    @objc(runBlock:queue:) class func run(_ block: @escaping () -> Void, queue: dispatch_queue_t) -> SKAction {
        nonisolated(unsafe) let work = block
        nonisolated(unsafe) let target = queue
        return wrap(.run { _ in target.async { work() } })
    }
    @objc(runAction:onChildWithName:) class func run(_ action: SKAction, onChildWithName name: String) -> SKAction { wrap(.run(action.engineAction, onChildWithName: name)) }
    @objc(customActionWithDuration:actionBlock:) class func customAction(withDuration duration: TimeInterval, actionBlock block: @escaping (SKNode, CGFloat) -> Void) -> SKAction {
        nonisolated(unsafe) let work = block
        return wrap(.customAction(duration: .seconds(duration)) { node, elapsed in
            guard let wrapper = node.owner as? SKNode else { return }
            work(wrapper, CGFloat(ActionModel.seconds(elapsed)))
        })
    }
    @objc(actionNamed:) convenience init?(named name: String) { self.init() }
    @objc(actionNamed:duration:) convenience init?(named name: String, duration: TimeInterval) { self.init() }
    @objc(actionNamed:fromURL:) convenience init?(named name: String, from url: URL) { self.init() }
    @objc(actionNamed:fromURL:duration:) convenience init?(named name: String, from url: URL, duration: TimeInterval) { self.init() }
}

@objc(SKAudioNode) @implementation
extension SKAction {
    @objc(stereoPanTo:duration:) class func stereoPan(to v: Float, duration: TimeInterval) -> SKAction { wrap(.stereoPan(to: v, duration: .seconds(duration))) }
    @objc(stereoPanBy:duration:) class func stereoPan(by v: Float, duration: TimeInterval) -> SKAction { wrap(.stereoPan(by: v, duration: .seconds(duration))) }
    @objc(changeReverbTo:duration:) class func changeReverb(to v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(changeReverbBy:duration:) class func changeReverb(by v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(changeObstructionTo:duration:) class func changeObstruction(to v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(changeObstructionBy:duration:) class func changeObstruction(by v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(changeOcclusionTo:duration:) class func changeOcclusion(to v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
    @objc(changeOcclusionBy:duration:) class func changeOcclusion(by v: Float, duration: TimeInterval) -> SKAction { wrap(.wait(for: .seconds(duration))) }
}

@objc(SKWarpable) @implementation
extension SKAction {
    @objc(warpTo:duration:) class func warp(to warp: SKWarpGeometry, duration: TimeInterval) -> SKAction? { (warp as? SKWarpGeometryGrid).map { wrap(.warp(to: $0.engineGrid, duration: .seconds(duration))) } }
    @objc(animateWithWarps:times:) class func animate(withWarps warps: [SKWarpGeometry], times: [NSNumber]) -> SKAction? { animate(withWarps: warps, times: times, restore: false) }
    @objc(animateWithWarps:times:restore:) class func animate(withWarps warps: [SKWarpGeometry], times: [NSNumber], restore: Bool) -> SKAction? {
        let grids = warps.compactMap { ($0 as? SKWarpGeometryGrid)?.engineGrid }
        guard grids.count == warps.count else { return nil }
        return Action.animate(withWarps: grids, times: times.map(\.doubleValue), restore: restore).map { wrap($0) }
    }
}

extension SKAction {
    /// The engine action to run, with the duration, speed and timing set on this action.
    @nonobjc final var engineAction: SpriteGraph.Action { model.engine }
    /// An action of this class that runs the given engine action.
    @nonobjc final class func wrap(_ action: SpriteGraph.Action) -> SKAction { wrap(model: ActionModel(action)) }
    /// An action of this class with the given model.
    @nonobjc final class func wrap(model: ActionModel) -> SKAction {
        let result = self.init()
        result.model = model
        return result
    }
    /// The engine's textures for the given textures.
    @nonobjc final class func engineTextures(_ textures: [SKTexture]) -> [SpriteCore.Texture] { textures.map(\.engineTexture) }
    /// The engine's path for a Core Graphics path.
    @nonobjc final class func path(_ path: CGPath) -> SpriteCore.Path { path.enginePath }
    /// How long a sound file in the main bundle plays, in seconds: 0 when it cannot be found or read.
    @nonobjc final class func soundLength(named name: String) -> Double {
        // A name without an extension is looked for as a WAVE file.
        guard let url = Bundle.main.url(forResource: name, withExtension: nil) ?? Bundle.main.url(forResource: name, withExtension: "wav") else { return 0 }
        if let bytes = try? Data(contentsOf: url), let seconds = SoundFileLength.seconds(ofWAVE: [UInt8](bytes)) { return seconds }
        guard let file = try? AVAudioFile(forReading: url), file.processingFormat.sampleRate > 0 else { return 0 }
        return Double(file.length) / file.processingFormat.sampleRate
    }
}

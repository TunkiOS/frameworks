import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKAction {
    var duration: TimeInterval = 0
    var timingMode: SKActionTimingMode = SKActionTimingMode(rawValue: 0)!
    var timingFunction: SKActionTimingFunction = { $0 }
    var speed: CGFloat = 0
    @objc(reversedAction) func reversed() -> SKAction { self }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}

@objc(MixerControl) @implementation
extension SKAction {
    @objc(changeVolumeTo:duration:) class func changeVolume(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeVolumeBy:duration:) class func changeVolume(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
}

@objc(NodeWithPhysicsBody) @implementation
extension SKAction {
    @objc(changeChargeTo:duration:) class func changeCharge(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeChargeBy:duration:) class func changeCharge(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeMassTo:duration:) class func changeMass(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeMassBy:duration:) class func changeMass(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyForce:duration:) class func applyForce(_ force: CGVector, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyForce:atPoint:duration:) class func applyForce(_ force: CGVector, at point: CGPoint, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyTorque:duration:) class func applyTorque(_ torque: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyImpulse:duration:) class func applyImpulse(_ impulse: CGVector, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyImpulse:atPoint:duration:) class func applyImpulse(_ impulse: CGVector, at point: CGPoint, duration: TimeInterval) -> SKAction { self.init() }
    @objc(applyAngularImpulse:duration:) class func applyAngularImpulse(_ impulse: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
}

@objc(PlaybackControl) @implementation
extension SKAction {
    @objc(play) class func play() -> SKAction { self.init() }
    @objc(pause) class func pause() -> SKAction { self.init() }
    @objc(stop) class func stop() -> SKAction { self.init() }
    @objc(changePlaybackRateTo:duration:) class func changePlaybackRate(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changePlaybackRateBy:duration:) class func changePlaybackRate(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
}

@objc(SKActions) @implementation
extension SKAction {
    @objc(moveBy:duration:) class func move(by delta: CGVector, duration: TimeInterval) -> SKAction { self.init() }
    @objc(moveByX:y:duration:) class func moveBy(x deltaX: CGFloat, y deltaY: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(moveTo:duration:) class func move(to location: CGPoint, duration: TimeInterval) -> SKAction { self.init() }
    @objc(moveToX:duration:) class func moveTo(x: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(moveToY:duration:) class func moveTo(y: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(rotateByAngle:duration:) class func rotate(byAngle radians: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(rotateToAngle:duration:) class func rotate(toAngle radians: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(rotateToAngle:duration:shortestUnitArc:) class func rotate(toAngle radians: CGFloat, duration: TimeInterval, shortestUnitArc: Bool) -> SKAction { self.init() }
    @objc(resizeByWidth:height:duration:) class func resize(byWidth width: CGFloat, height: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(resizeToWidth:height:duration:) class func resize(toWidth width: CGFloat, height: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(resizeToWidth:duration:) class func resize(toWidth width: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(resizeToHeight:duration:) class func resize(toHeight height: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleBy:duration:) class func scale(by scale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleXBy:y:duration:) class func scaleX(by xScale: CGFloat, y yScale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleTo:duration:) class func scale(to scale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleXTo:y:duration:) class func scaleX(to xScale: CGFloat, y yScale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleXTo:duration:) class func scaleX(to scale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleYTo:duration:) class func scaleY(to scale: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(scaleToSize:duration:) class func scale(to size: CGSize, duration: TimeInterval) -> SKAction { self.init() }
    @objc(sequence:) class func sequence(_ actions: [SKAction]) -> SKAction { self.init() }
    @objc(group:) class func group(_ actions: [SKAction]) -> SKAction { self.init() }
    @objc(repeatAction:count:) class func `repeat`(_ action: SKAction, count: UInt) -> SKAction { self.init() }
    @objc(repeatActionForever:) class func repeatForever(_ action: SKAction) -> SKAction { self.init() }
    @objc(fadeInWithDuration:) class func fadeIn(withDuration duration: TimeInterval) -> SKAction { self.init() }
    @objc(fadeOutWithDuration:) class func fadeOut(withDuration duration: TimeInterval) -> SKAction { self.init() }
    @objc(fadeAlphaBy:duration:) class func fadeAlpha(by factor: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(fadeAlphaTo:duration:) class func fadeAlpha(to alpha: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(hide) class func hide() -> SKAction { self.init() }
    @objc(unhide) class func unhide() -> SKAction { self.init() }
    @objc(setTexture:) class func setTexture(_ texture: SKTexture) -> SKAction { self.init() }
    @objc(setNormalTexture:) class func setNormalTexture(_ texture: SKTexture) -> SKAction { self.init() }
    @objc(setTexture:resize:) class func setTexture(_ texture: SKTexture, resize: Bool) -> SKAction { self.init() }
    @objc(setNormalTexture:resize:) class func setNormalTexture(_ texture: SKTexture, resize: Bool) -> SKAction { self.init() }
    @objc(animateWithTextures:timePerFrame:) class func animate(with textures: [SKTexture], timePerFrame sec: TimeInterval) -> SKAction { self.init() }
    @objc(animateWithNormalTextures:timePerFrame:) class func animate(withNormalTextures textures: [SKTexture], timePerFrame sec: TimeInterval) -> SKAction { self.init() }
    @objc(animateWithTextures:timePerFrame:resize:restore:) class func animate(with textures: [SKTexture], timePerFrame sec: TimeInterval, resize: Bool, restore: Bool) -> SKAction { self.init() }
    @objc(animateWithNormalTextures:timePerFrame:resize:restore:) class func animate(withNormalTextures textures: [SKTexture], timePerFrame sec: TimeInterval, resize: Bool, restore: Bool) -> SKAction { self.init() }
    @objc(playSoundFileNamed:waitForCompletion:) class func playSoundFileNamed(_ soundFile: String, waitForCompletion wait: Bool) -> SKAction { self.init() }
    @objc(colorizeWithColor:colorBlendFactor:duration:) class func colorize(with color: SKColor, colorBlendFactor: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(colorizeWithColorBlendFactor:duration:) class func colorize(withColorBlendFactor colorBlendFactor: CGFloat, duration sec: TimeInterval) -> SKAction { self.init() }
    @objc(falloffTo:duration:) class func falloff(to falloff: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(falloffBy:duration:) class func falloff(by falloff: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(followPath:duration:) class func follow(_ path: CGPath, duration: TimeInterval) -> SKAction { self.init() }
    @objc(followPath:asOffset:orientToPath:duration:) class func follow(_ path: CGPath, asOffset offset: Bool, orientToPath orient: Bool, duration: TimeInterval) -> SKAction { self.init() }
    @objc(followPath:speed:) class func follow(_ path: CGPath, speed: CGFloat) -> SKAction { self.init() }
    @objc(followPath:asOffset:orientToPath:speed:) class func follow(_ path: CGPath, asOffset offset: Bool, orientToPath orient: Bool, speed: CGFloat) -> SKAction { self.init() }
    @objc(speedBy:duration:) class func speed(by speed: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(speedTo:duration:) class func speed(to speed: CGFloat, duration: TimeInterval) -> SKAction { self.init() }
    @objc(reachTo:rootNode:duration:) class func reach(to position: CGPoint, rootNode root: SKNode, duration: TimeInterval) -> SKAction { self.init() }
    @objc(reachTo:rootNode:velocity:) class func reach(to position: CGPoint, rootNode root: SKNode, velocity: CGFloat) -> SKAction { self.init() }
    @objc(reachToNode:rootNode:duration:) class func reach(to node: SKNode, rootNode root: SKNode, duration sec: TimeInterval) -> SKAction { self.init() }
    @objc(reachToNode:rootNode:velocity:) class func reach(to node: SKNode, rootNode root: SKNode, velocity: CGFloat) -> SKAction { self.init() }
    @objc(strengthTo:duration:) class func strength(to strength: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(strengthBy:duration:) class func strength(by strength: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(waitForDuration:) class func wait(forDuration duration: TimeInterval) -> SKAction { self.init() }
    @objc(waitForDuration:withRange:) class func wait(forDuration duration: TimeInterval, withRange durationRange: TimeInterval) -> SKAction { self.init() }
    @objc(removeFromParent) class func removeFromParent() -> SKAction { self.init() }
    @objc(performSelector:onTarget:) class func perform(_ selector: Selector, onTarget target: Any) -> SKAction { self.init() }
    @objc(runBlock:) class func run(_ block: @escaping () -> Void) -> SKAction { self.init() }
    @objc(runBlock:queue:) class func run(_ block: @escaping () -> Void, queue: dispatch_queue_t) -> SKAction { self.init() }
    @objc(runAction:onChildWithName:) class func run(_ action: SKAction, onChildWithName name: String) -> SKAction { self.init() }
    @objc(customActionWithDuration:actionBlock:) class func customAction(withDuration duration: TimeInterval, actionBlock block: @escaping (SKNode, CGFloat) -> Void) -> SKAction { self.init() }
    @objc(actionNamed:) convenience init?(named name: String) { self.init() }
    @objc(actionNamed:duration:) convenience init?(named name: String, duration: TimeInterval) { self.init() }
    @objc(actionNamed:fromURL:) convenience init?(named name: String, from url: URL) { self.init() }
    @objc(actionNamed:fromURL:duration:) convenience init?(named name: String, from url: URL, duration: TimeInterval) { self.init() }
}

@objc(SKAudioNode) @implementation
extension SKAction {
    @objc(stereoPanTo:duration:) class func stereoPan(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(stereoPanBy:duration:) class func stereoPan(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeReverbTo:duration:) class func changeReverb(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeReverbBy:duration:) class func changeReverb(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeObstructionTo:duration:) class func changeObstruction(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeObstructionBy:duration:) class func changeObstruction(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeOcclusionTo:duration:) class func changeOcclusion(to v: Float, duration: TimeInterval) -> SKAction { self.init() }
    @objc(changeOcclusionBy:duration:) class func changeOcclusion(by v: Float, duration: TimeInterval) -> SKAction { self.init() }
}

@objc(SKWarpable) @implementation
extension SKAction {
    @objc(warpTo:duration:) class func warp(to warp: SKWarpGeometry, duration: TimeInterval) -> SKAction? { nil }
    @objc(animateWithWarps:times:) class func animate(withWarps warps: [SKWarpGeometry], times: [NSNumber]) -> SKAction? { nil }
    @objc(animateWithWarps:times:restore:) class func animate(withWarps warps: [SKWarpGeometry], times: [NSNumber], restore: Bool) -> SKAction? { nil }
}

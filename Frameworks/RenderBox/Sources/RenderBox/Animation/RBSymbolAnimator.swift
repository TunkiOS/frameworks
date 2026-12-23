//
//  RBSymbolAnimator.swift
//  RenderBox
//

#if !canImport(ObjectiveC)
public import Foundation
public import RenderBoxCxx

// MARK: - RBSymbolAnimatorObserver

public protocol RBSymbolAnimatorObserver: AnyObject {
    func symbolAnimatorDidChange(_ animator: RBSymbolAnimator)
}

// MARK: - RBSymbolAnimator

public class RBSymbolAnimator: NSObject {
    // MARK: - Properties

    public var glyph: AnyObject?
    public var renderingMode: RBSymbolRenderingMode = .preferred
    public var flipsRightToLeft: Bool = false
    public var variableValue: Double = 0
    public var opacities: RBColor = .clear
    public var isHidden: Bool = false
    public var scaleLevel: RBSymbolScaleLevel = .normal
    public var anchorPoint: CGPoint = .zero
    public var position: CGPoint = .zero
    public var size: CGSize = .zero
    public var presentationPosition: CGPoint = .zero
    public var currentTime: Double = 0
    public private(set) var maxVelocity: Double = 0
    public private(set) var version: UInt32 = 0
    public private(set) var isAnimating: Bool = false
    public private(set) var alignmentRect: CGRect = .zero
    public private(set) var unroundedAlignmentRect: CGRect = .zero
    public private(set) var styleMask: UInt32 = 0
    public var depth: UInt32 = 0
    public private(set) var boundingRect: CGRect = .zero

    public override init() {
        super.init()
    }

    // MARK: - Animation Management

    public func addAnimation(_ animation: RBSymbolAnimation, options: Any?) -> UInt32 {
        _openRenderBoxUnimplementedFailure()
    }

    public func removeAllAnimations() {
        _openRenderBoxUnimplementedFailure()
    }

    public func removeAnimation(_ animation: RBSymbolAnimation) {
        _openRenderBoxUnimplementedFailure()
    }

    public func removeAnimation(withID animationID: UInt32) {
        _openRenderBoxUnimplementedFailure()
    }

    public func cancelAllAnimations() {
        _openRenderBoxUnimplementedFailure()
    }

    public func cancelAnimation(_ animation: RBSymbolAnimation) {
        _openRenderBoxUnimplementedFailure()
    }

    public func cancelAnimation(withID animationID: UInt32) {
        _openRenderBoxUnimplementedFailure()
    }

    public func setPriority(_ priority: Float, ofAnimationWithID animationID: UInt32) {
        _openRenderBoxUnimplementedFailure()
    }

    // MARK: - Update

    public func beginUpdate(with mode: RBSymbolRenderingMode) -> RBSymbolUpdate {
        _openRenderBoxUnimplementedFailure()
    }

    public func beginUpdate(with mode: RBSymbolRenderingMode, position: UnsafePointer<CGPoint>?, size: UnsafePointer<CGSize>?, flags: RBSymbolUpdateFlags) -> RBSymbolUpdate {
        _openRenderBoxUnimplementedFailure()
    }

    public func end(_ update: RBSymbolUpdate) {}

    public func copyDebugDescription(for update: RBSymbolUpdate) -> Any? {
        _openRenderBoxUnimplementedFailure()
    }

    // MARK: - Color

    public func color(forStyle style: UInt32) -> RBColor {
        _openRenderBoxUnimplementedFailure()
    }

    public func setColor(_ color: RBColor, forStyle style: UInt32) {
        _openRenderBoxUnimplementedFailure()
    }

    // MARK: - Observer

    public func addObserver(_ observer: any RBSymbolAnimatorObserver) {
        _openRenderBoxUnimplementedFailure()
    }

    public func removeObserver(_ observer: any RBSymbolAnimatorObserver) {
        _openRenderBoxUnimplementedFailure()
    }
}
#endif

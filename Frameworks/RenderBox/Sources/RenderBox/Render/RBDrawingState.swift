//
//  RBDrawingState.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import Foundation
public import CoreGraphics
public import RenderBoxCxx

extension RBDrawingState {
    init(borrowing list: RBDisplayList) {
        self.init(rawValue: OpaquePointer(Unmanaged.passUnretained(list).toOpaque()))
    }

    private var owner: Unmanaged<RBDisplayList> {
        .fromOpaque(UnsafeRawPointer(rawValue))
    }

    public var displayList: RBDisplayList { owner.takeUnretainedValue() }
    public var defaultColorSpace: RBColor.ColorSpace { displayList.defaultColorSpace }
    public var identifier: UInt32 { 0 }
    public func setIdentifier(_ identifier: UInt32, namespace: UUID?) {}
    public var identifierNamespace: RBUUID { RBUUID() }
    public func setIdentifier(_ identifier: UInt32, in ns: RBUUID) {}
    public func setTransition(_ transition: RBTransition?) {}
    public func setAttribute(_ value: Any, forKey attribute: UInt32) {}
    public func addAnimation(_ animation: RBAnimation?, id: RBUUID) {}
    public var clipBoundingBox: CGRect { .null }

    public func copy() -> Self {
        _ = owner.retain()
        return self
    }

    public func destroy() { owner.release() }

    public var ctm: CGAffineTransform {
        get { .identity }
        nonmutating set {}
    }

    public func concatenate(_ transform: CGAffineTransform) {}
    public func translate(x: CGFloat, y: CGFloat) {}
    public func scale(x: CGFloat, y: CGFloat) {}
    public func rotate(by radians: CGFloat) {}

    public func clip(shape: RBShape, mode: UInt32) {}
    public func clip(shape: RBShape, alpha: Float, mode: UInt32) {}
    public func draw(shape: RBShape, fill: RBFill, alpha: Float, blendMode: RBBlendMode) {}
    public func draw(contents: any RBDisplayListContents) {}
    public func draw(contents: any RBDisplayListContents, alpha: Float) {}
    public func beginLayer(flags: RBLayerFlags) -> Self { self }
    public func draw(layer: Self, alpha: Float, blendMode: RBBlendMode) {}
    public func clip(layer: Self, alpha: Float, mode: UInt32) {}

    public static func from(_ context: CGContext, alpha: UnsafeMutablePointer<Float>, blendMode: UnsafeMutablePointer<RBBlendMode>) -> Self? { nil }

    public func beginCGContext(alpha: Float, flags: UInt32) -> CGContext {
        displayList.beginCGContext(withAlpha: alpha, flags: flags)
    }

    public func endCGContext() {}

    public func addPredicate(_ predicate: RBDisplayListPredicate) {}
    public func addTransform(_ transform: RBDisplayListTransform) {}
    public func addProjection(_ matrix: UnsafePointer<Float>) {}
    public func addAffineTransform(_ transform: UnsafePointer<CGAffineTransform>) {}
    public func addRotation(angle: CGFloat, anchor: CGPoint) {}
    public func addRotation3D(
        angle: CGFloat,
        axisX: Float, axisY: Float, axisZ: Float,
        anchorX: Float, anchorY: Float, anchorZ: Float,
        perspective: CGFloat,
        flipWidth: CGFloat
    ) {}
    public func addPathProjection(
        startPoint: CGPoint,
        endPoint: CGPoint,
        path: RBPath,
        transform: UnsafePointer<CGAffineTransform>,
        flags: UInt32
    ) {}
    public func addBlur(radius: CGFloat, bounds: CGRect, flags: RBBlurFlags) {}
    public func addVariableBlur(radius: CGFloat, mask: RBFill, bounds: CGRect, flags: RBBlurFlags) {}
    public func addVariableBlurLayer(
        layer: Self,
        alpha: Float,
        scale: CGFloat,
        radius: CGFloat,
        bounds: CGRect,
        flags: RBBlurFlags
    ) {}
    public func addColorMatrix(_ matrix: UnsafePointer<Float>, flags: RBColorFilterFlags) {}
    public func addColorMultiply(_ color: RBColor, flags: RBColorFilterFlags) {}
    public func addAlphaMultiply(_ color: RBColor, flags: RBColorFilterFlags) {}
    public func addAlphaMultiply(_ color: RBColor, colorSpace: RBColor.ColorSpace, flags: RBColorFilterFlags) {}
    public func addHueRotation(_ radians: CGFloat, flags: RBColorFilterFlags) {}
    public func addSaturation(_ amount: Float, flags: RBColorFilterFlags) {}
    public func addBrightness(_ amount: Float, flags: RBColorFilterFlags) {}
    public func addContrast(_ amount: Float, flags: RBColorFilterFlags) {}
    public func addColorInvert(_ amount: Float, flags: RBColorFilterFlags) {}
    public func addGrayscale(_ amount: Float, flags: RBColorFilterFlags) {}
    public func addLuminanceToAlpha(flags: RBColorFilterFlags) {}
    public func addAlphaThreshold(min: Float, max: Float, color: RBColor) {}
    public func addAlphaGradient(
        stopCount count: Int,
        colors: UnsafePointer<RBColor>,
        locations: UnsafePointer<CGFloat>,
        flags: RBGradientFlags
    ) {}
    public func addShadow(
        radius: CGFloat,
        offset: CGSize,
        color: RBColor,
        blendMode: RBBlendMode,
        flags: RBShadowFlags
    ) {}
    public func addShadow(
        radius: CGFloat,
        midpoint: Float,
        offset: CGSize,
        color: RBColor,
        colorSpace: RBColor.ColorSpace,
        blendMode: RBBlendMode,
        flags: RBShadowFlags
    ) {}
    public func addShader(_ shader: RBShader, maxSampleOffset: CGSize, bounds: UnsafePointer<CGRect>?, flags: RBShaderFilterFlags) {}
    public func addMonochrome(amount: Float, color: RBColor, bias: Float, flags: RBColorFilterFlags) {}
    public func addLuminanceCurve(_ curve: UnsafePointer<Float>, color: RBColor, flags: RBColorFilterFlags) {}
    public func addColorCurves(_ curves: UnsafePointer<Float>, flags: RBColorFilterFlags) {}
}
#endif

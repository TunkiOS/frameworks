//
//  RBSymbolUpdate.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import CoreGraphics
public import RenderBoxCxx.C

extension RBSymbolUpdate {
    public var nextTime: Double { .infinity }
    public var styleMask: UInt32 { 0 }
    public var groupCount: Int { 0 }

    public func groupSize(group: Int) -> Int { 0 }

    public func templateImage(scale: UnsafeMutablePointer<Double>?, opacity: UnsafeMutablePointer<Float>?) -> CGImage? {
        nil
    }

    public func draw(in state: RBDrawingState, resolver: @escaping (RBSymbolStyle, String?) -> RBColor) {}
}

extension RBSymbolUpdateLayer {
    public var drawingOpacity: Float { 0 }
    public var style: RBSymbolStyle { .primary }
    public var colorName: String? { nil }
    public var defaultColor: CGColor? { nil }

    public func draw(in state: RBDrawingState, color: RBColor, opacity: Float, blendMode: RBBlendMode, flags: RBSymbolUpdateLayerFlags) {}

    public func clip(in state: RBDrawingState, alpha: Float, mode: UInt32, flags: RBSymbolUpdateLayerFlags) {}

    public func path(transform: UnsafeMutablePointer<CGAffineTransform>, flags: RBSymbolUpdateLayerFlags) -> RBPath {
        transform.pointee = .identity
        return .null
    }
}
#endif

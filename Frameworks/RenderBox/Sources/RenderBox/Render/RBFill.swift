//
//  RBFill.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import Foundation
public import CoreGraphics
public import RenderBoxCxx

public class RBFill: NSObject {
    public func setColor(_ color: RBColor) {}
    public func concat(_ transform: CGAffineTransform) {}
    public func setShader(_ shader: RBShader, bounds: UnsafePointer<CGRect>?, flags: UInt32) {}

    public func setImage(_ image: RBImage, transform: CGAffineTransform, interpolation: RBInterpolationMode, tint: RBColor, flags: UInt32) {}
    public func set9PartImage(
        _ image: RBImage, transform: CGAffineTransform, destination: CGRect, insets: RBImageCapInsets,
        repeats: Bool, interpolation: RBInterpolationMode, tint: RBColor, flags: UInt32
    ) {}
    public func setTiledImage(_ image: RBImage, transform: CGAffineTransform, source: CGRect, interpolation: RBInterpolationMode, tint: RBColor, flags: UInt32) {}

    public func setAxial(
        start: CGPoint, end: CGPoint, count: Int, colors: UnsafePointer<RBColor>, locations: UnsafePointer<CGFloat>?, flags: RBGradientFlags
    ) {}
    public func setRadial(
        center: CGPoint, start: CGFloat, end: CGFloat, count: Int, colors: UnsafePointer<RBColor>, locations: UnsafePointer<CGFloat>?, flags: RBGradientFlags
    ) {}
    public func setRadial(
        start: CGPoint, startRadius: CGFloat, end: CGPoint, endRadius: CGFloat, count: Int,
        colors: UnsafePointer<RBColor>, locations: UnsafePointer<CGFloat>?, flags: RBGradientFlags
    ) {}
    public func setConic(
        center: CGPoint, angle: CGFloat, count: Int, colors: UnsafePointer<RBColor>, locations: UnsafePointer<CGFloat>?, flags: RBGradientFlags
    ) {}
    public func setAngular(
        center: CGPoint, start: CGFloat, end: CGFloat, count: Int, colors: UnsafePointer<RBColor>,
        colorSpace: RBColor.ColorSpace, locations: UnsafePointer<CGFloat>?, flags: RBGradientFlags
    ) {}
    public func setMesh(
        type: UInt32, positions: UnsafePointer<Float>, colors: UnsafePointer<RBColor>, count: UInt, width: UInt,
        background: RBColor, colorSpace: RBColor.ColorSpace, flags: UInt32
    ) {}
}
#endif

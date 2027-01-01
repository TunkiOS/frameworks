//
//  WindowBackground.swift
//  SwiftUI
//
//  Status: Partial
//
//  The window background style, drawn as the background style, and
//  containerCornerOffset, which changes nothing: windows here have square
//  corners. That modifier is SwiftUICore's in the SDK.

#if os(macOS)
public import SwiftUICore

/// A shape style that paints with the window's background: the
/// environment's background style, following its color scheme.
@available(SwiftUI_v5_0, *)
public struct WindowBackgroundShapeStyle: ShapeStyle {
    /// Creates a style that paints with the window's background.
    public init() {}

    /// Resolves this style for a shape by using the background style.
    public func _apply(to shape: inout _ShapeStyle_Shape) {
        BackgroundStyle()._apply(to: &shape)
    }

    /// Reports this style's type information, which is the background style's.
    public static func _apply(to type: inout _ShapeStyle_ShapeType) {
        BackgroundStyle._apply(to: &type)
    }
}

@available(SwiftUI_v7_0, *)
extension View {
    /// Keeps content clear of a container's rounded corners. Windows here
    /// are rectangular, so the view is neither moved nor resized.
    nonisolated public func containerCornerOffset(_ edges: Edge.Set, sizeToFit: Bool = false) -> some View {
        self
    }
}
#endif

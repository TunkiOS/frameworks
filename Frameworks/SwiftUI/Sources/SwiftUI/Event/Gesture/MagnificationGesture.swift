//
//  MagnificationGesture.swift
//  SwiftUI
//
//  Status: Implemented

public import Foundation
import AttributeGraph
@_spi(ForSwiftUIOnly)
public import SwiftUICore

/// A gesture that recognizes a magnification motion and tracks the amount
/// of magnification.
///
/// This implementation delivers one touch at a time, so the gesture never begins.
@available(SwiftUI_v1_0, *)
public struct MagnificationGesture: PrimitiveGesture, Gesture {
    /// The minimum required delta before the gesture starts.
    public var minimumScaleDelta: CGFloat

    nonisolated public init(minimumScaleDelta: CGFloat = 0.01) {
        self.minimumScaleDelta = minimumScaleDelta
    }

    nonisolated public static func _makeGesture(
        gesture: _GraphValue<MagnificationGesture>,
        inputs: _GestureInputs
    ) -> _GestureOutputs<CGFloat> {
        EmptyGesture<CGFloat>._makeGesture(gesture: _GraphValue(Attribute(value: EmptyGesture<CGFloat>())), inputs: inputs)
    }

    public typealias Value = CGFloat
}

@available(*, unavailable)
extension MagnificationGesture: Sendable {}

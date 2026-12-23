//
//  ScrollPosition.swift
//  SwiftUICore

package import Foundation

public struct ScrollPosition {
    /// The edge and the point last asked for. Nothing scrolls to
    /// them yet: they are kept so the position reads back what it was told.
    package var requestedEdge: Edge?
    package var requestedPoint: CGPoint?

    /// A position that asks for nothing.
    package init() {}
}

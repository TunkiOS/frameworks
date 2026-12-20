import Foundation
import simd

// Swift-only API of the framework: conveniences over members the Objective-C
// interface marks as refined for Swift, and the deprecated playground preview.

@available(iOS 10.0, macOS 10.12, tvOS 10.0, watchOS 3.0, *)
extension SKWarpGeometryGrid {
    /// A grid like this one with the source positions replaced.
    public func replacingBySourcePositions(positions source: [SIMD2<Float>]) -> SKWarpGeometryGrid {
        source.withUnsafeBufferPointer { __replacingSourcePositions($0.baseAddress!) }
    }

    /// A grid like this one with the destination positions replaced.
    public func replacingByDestinationPositions(positions destination: [SIMD2<Float>]) -> SKWarpGeometryGrid {
        destination.withUnsafeBufferPointer { __replacingDestPositions($0.baseAddress!) }
    }
}

extension SKTexture {
    /// A text preview for playgrounds.
    @available(*, deprecated, message: "SKTexture.customPlaygroundQuickLook will be removed in a future Swift version")
    public var customPlaygroundQuickLook: PlaygroundQuickLook { .text(String(describing: self)) }
}

extension SKTextureAtlas {
    /// A text preview for playgrounds.
    @available(*, deprecated, message: "SKTextureAtlas.customPlaygroundQuickLook will be removed in a future Swift version")
    public var customPlaygroundQuickLook: PlaygroundQuickLook { .text(String(describing: self)) }
}

extension SKSpriteNode {
    /// A text preview for playgrounds.
    @available(*, deprecated, message: "SKSpriteNode.customPlaygroundQuickLook will be removed in a future Swift version")
    @MainActor @preconcurrency public var customPlaygroundQuickLook: PlaygroundQuickLook { .text(String(describing: self)) }
}

extension SKShapeNode {
    /// A text preview for playgrounds.
    @available(*, deprecated, message: "SKShapeNode.customPlaygroundQuickLook will be removed in a future Swift version")
    @MainActor @preconcurrency public var customPlaygroundQuickLook: PlaygroundQuickLook { .text(String(describing: self)) }
}

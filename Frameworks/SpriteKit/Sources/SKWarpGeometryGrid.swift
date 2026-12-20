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
extension SKWarpGeometryGrid {
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc(gridWithColumns:rows:) convenience init(columns cols: Int, rows: Int) { self.init() }
    @objc(initWithColumns:rows:sourcePositions:destPositions:) init(__columns cols: Int, rows: Int, sourcePositions: UnsafePointer<vector_float2>?, destPositions: UnsafePointer<vector_float2>?) { super.init() }
    var numberOfColumns: Int { 0 }
    var numberOfRows: Int { 0 }
    var vertexCount: Int { 0 }
    @objc(sourcePositionAtIndex:) func sourcePosition(at index: Int) -> vector_float2 { vector_float2() }
    @objc(destPositionAtIndex:) func destPosition(at index: Int) -> vector_float2 { vector_float2() }
    @objc(gridByReplacingSourcePositions:) func __replacingSourcePositions(_ sourcePositions: UnsafePointer<vector_float2>) -> Self { self }
    @objc(gridByReplacingDestPositions:) func __replacingDestPositions(_ destPositions: UnsafePointer<vector_float2>) -> Self { self }
    @objc(init) public required override init() { super.init() }
}

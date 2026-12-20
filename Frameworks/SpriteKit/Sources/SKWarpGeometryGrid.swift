import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKWarpGeometryGrid {
    @nonobjc private let columnCount: Int
    @nonobjc private let rowCount: Int
    @nonobjc private let sources: [vector_float2]
    @nonobjc private let destinations: [vector_float2]

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        columnCount = 0
        rowCount = 0
        sources = []
        destinations = []
        super.init(coder: coder)
    }
    @objc(gridWithColumns:rows:) convenience init(columns cols: Int, rows: Int) {
        self.init(__columns: cols, rows: rows, sourcePositions: nil, destPositions: nil)
    }
    @objc(initWithColumns:rows:sourcePositions:destPositions:) init(__columns cols: Int, rows: Int, sourcePositions: UnsafePointer<vector_float2>?, destPositions: UnsafePointer<vector_float2>?) {
        let columns = max(cols, 1), rowTotal = max(rows, 1)
        let count = (columns + 1) * (rowTotal + 1)
        columnCount = columns
        rowCount = rowTotal
        // Without positions, the vertices lie on a regular grid over the unit square.
        let regular = (0..<count).map { vector_float2(Float($0 % (columns + 1)) / Float(columns), Float($0 / (columns + 1)) / Float(rowTotal)) }
        sources = sourcePositions.map { Array(UnsafeBufferPointer(start: $0, count: count)) } ?? regular
        destinations = destPositions.map { Array(UnsafeBufferPointer(start: $0, count: count)) } ?? regular
        super.init()
    }
    /// Creates a grid of the given size, optionally with source and destination vertex positions.
    @nonobjc public convenience init(columns: Int, rows: Int, sourcePositions: [SIMD2<Float>] = [SIMD2<Float>](), destinationPositions: [SIMD2<Float>] = [SIMD2<Float>]()) {
        let count = (max(columns, 1) + 1) * (max(rows, 1) + 1)
        precondition(sourcePositions.isEmpty || sourcePositions.count == count, "sourcePositions must have one position per vertex")
        precondition(destinationPositions.isEmpty || destinationPositions.count == count, "destinationPositions must have one position per vertex")
        // The positions are copied to buffers that outlive the call, as an initializer cannot be called inside a closure.
        let source = UnsafeMutablePointer<SIMD2<Float>>.allocate(capacity: max(sourcePositions.count, 1))
        let destination = UnsafeMutablePointer<SIMD2<Float>>.allocate(capacity: max(destinationPositions.count, 1))
        defer { source.deallocate(); destination.deallocate() }
        source.initialize(from: sourcePositions, count: sourcePositions.count)
        destination.initialize(from: destinationPositions, count: destinationPositions.count)
        self.init(__columns: columns, rows: rows,
                  sourcePositions: sourcePositions.isEmpty ? nil : UnsafePointer(source),
                  destPositions: destinationPositions.isEmpty ? nil : UnsafePointer(destination))
    }

    var numberOfColumns: Int { columnCount }
    var numberOfRows: Int { rowCount }
    var vertexCount: Int { sources.count }
    @objc(sourcePositionAtIndex:) func sourcePosition(at index: Int) -> vector_float2 { sources[index] }
    @objc(destPositionAtIndex:) func destPosition(at index: Int) -> vector_float2 { destinations[index] }
    @objc(gridByReplacingSourcePositions:) func __replacingSourcePositions(_ sourcePositions: UnsafePointer<vector_float2>) -> Self {
        let made = SKWarpGeometryGrid(__columns: columnCount, rows: rowCount, sourcePositions: sourcePositions, destPositions: destinations)
        return unsafeDowncast(made, to: Self.self)
    }
    @objc(gridByReplacingDestPositions:) func __replacingDestPositions(_ destPositions: UnsafePointer<vector_float2>) -> Self {
        let made = SKWarpGeometryGrid(__columns: columnCount, rows: rowCount, sourcePositions: sources, destPositions: destPositions)
        return unsafeDowncast(made, to: Self.self)
    }
    @objc(init) public required override init() {
        columnCount = 1
        rowCount = 1
        sources = [[0, 0], [1, 0], [0, 1], [1, 1]]
        destinations = sources
        super.init()
    }
}

extension SKWarpGeometryGrid {
    /// The grid as the engine's warp grid.
    @nonobjc final var engineGrid: WarpGeometryGrid {
        let count = vertexCount
        let source = (0..<count).map { sourcePosition(at: $0) }
        let destination = (0..<count).map { destPosition(at: $0) }
        return WarpGeometryGrid(columns: numberOfColumns, rows: numberOfRows, sourcePositions: source, destinationPositions: destination)!
    }
}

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
        let layout = WarpGridLayout(columns: coder.decodeInteger(forKey: "_numberOfColumns"), rows: coder.decodeInteger(forKey: "_numberOfRows"))
        func positions(_ key: String) -> [vector_float2] {
            let pairs = (coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: key) as? NSArray ?? []).compactMap { $0 as? [NSNumber] }
            guard pairs.count == layout.vertexCount, pairs.allSatisfy({ $0.count == 2 }) else { return layout.regularPositions }
            return pairs.map { vector_float2($0[0].floatValue, $0[1].floatValue) }
        }
        columnCount = layout.columns
        rowCount = layout.rows
        sources = positions("_sourcePositions")
        destinations = positions("_destPositions")
        super.init(coder: coder)
    }
    /// Writes the grid's size and the positions of its vertices, each as a pair of numbers.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        func values(_ positions: [vector_float2]) -> NSMutableArray { NSMutableArray(array: positions.map { [NSNumber(value: $0.x), NSNumber(value: $0.y)] as NSArray }) }
        coder.encode(1, forKey: "_SKWarpGeometryGridVersion")
        coder.encode(columnCount, forKey: "_numberOfColumns")
        coder.encode(rowCount, forKey: "_numberOfRows")
        coder.encode(values(sources), forKey: "_sourcePositions")
        coder.encode(values(destinations), forKey: "_destPositions")
    }
    @objc(gridWithColumns:rows:) convenience init(columns cols: Int, rows: Int) {
        self.init(__columns: cols, rows: rows, sourcePositions: nil, destPositions: nil)
    }
    @objc(initWithColumns:rows:sourcePositions:destPositions:) init(__columns cols: Int, rows: Int, sourcePositions: UnsafePointer<vector_float2>?, destPositions: UnsafePointer<vector_float2>?) {
        let layout = WarpGridLayout(columns: cols, rows: rows)
        let count = layout.vertexCount
        columnCount = layout.columns
        rowCount = layout.rows
        // Without positions, the vertices lie on a regular grid over the unit square.
        sources = sourcePositions.map { Array(UnsafeBufferPointer(start: $0, count: count)) } ?? layout.regularPositions
        destinations = destPositions.map { Array(UnsafeBufferPointer(start: $0, count: count)) } ?? layout.regularPositions
        super.init()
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
        let layout = WarpGridLayout(columns: 1, rows: 1)
        columnCount = layout.columns
        rowCount = layout.rows
        sources = layout.regularPositions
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

// The overlay initializer is outside the implementation block so it is declared as the SDK declares it.
extension SKWarpGeometryGrid {
    /// Creates a grid of the given size, optionally with source and destination vertex positions.
    @available(iOS 10.0, macOS 10.12, tvOS 10.0, watchOS 3.0, *)
    public convenience init(columns: Int, rows: Int, sourcePositions: [SIMD2<Float>] = [SIMD2<Float>](), destinationPositions: [SIMD2<Float>] = [SIMD2<Float>]()) {
        let layout = WarpGridLayout(columns: columns, rows: rows)
        precondition(layout.accepts(sourcePositions), "sourcePositions must have one position per vertex")
        precondition(layout.accepts(destinationPositions), "destinationPositions must have one position per vertex")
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
}

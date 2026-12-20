import Foundation
import ObjectiveC
import simd

// QUIRK: the SDK's overlay exports the initializing entry point of
// SKWarpGeometryGrid(columns:rows:sourcePositions:destinationPositions:)
// (symbol suffix `cfc`), the function that code built against the SDK calls on
// an object it has allocated. Observed with `nm` on the SDK's library on macOS
// 27.3 and pinned by Scripts/test-spritekit.sh. Swift emits only the
// allocating entry point for a convenience initializer of a class this module
// implements, so the initializing one is written out here. It runs the
// designated initializer on the object it is given.

/// The initializing entry point of the grid's overlay initializer.
@_silgen_name("$sSo18SKWarpGeometryGridC9SpriteKitE7columns4rows15sourcePositions011destinationI0ABSi_SiSays5SIMD2VySfGGAKtcfc")
public func _initializeSKWarpGeometryGrid(
    _ columns: Int, _ rows: Int, _ sourcePositions: [SIMD2<Float>], _ destinationPositions: [SIMD2<Float>],
    _ allocated: __owned SKWarpGeometryGrid
) -> SKWarpGeometryGrid {
    typealias Initializer = @convention(c) (
        UnsafeMutableRawPointer, Selector, Int, Int, UnsafePointer<SIMD2<Float>>?, UnsafePointer<SIMD2<Float>>?
    ) -> UnsafeMutableRawPointer?
    let count = (max(columns, 1) + 1) * (max(rows, 1) + 1)
    precondition(sourcePositions.isEmpty || sourcePositions.count == count, "sourcePositions must have one position per vertex")
    precondition(destinationPositions.isEmpty || destinationPositions.count == count, "destinationPositions must have one position per vertex")
    let selector = NSSelectorFromString("initWithColumns:rows:sourcePositions:destPositions:")
    let implementation = unsafeBitCast(class_getMethodImplementation(SKWarpGeometryGrid.self, selector), to: Initializer.self)
    // The initializer consumes the object it runs on, so it gets its own reference.
    let receiver = Unmanaged.passRetained(allocated).toOpaque()
    return sourcePositions.withUnsafeBufferPointer { source in
        destinationPositions.withUnsafeBufferPointer { destination in
            let made = implementation(receiver, selector, columns, rows,
                                      sourcePositions.isEmpty ? nil : source.baseAddress,
                                      destinationPositions.isEmpty ? nil : destination.baseAddress)!
            return Unmanaged<SKWarpGeometryGrid>.fromOpaque(made).takeRetainedValue()
        }
    }
}

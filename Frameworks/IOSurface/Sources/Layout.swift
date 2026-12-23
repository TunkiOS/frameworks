import Foundation
import IOSurfacePrivate

extension SurfaceProperty {
    init(_ value: Any) {
        switch value {
        case let number as NSNumber: self = .number(number.intValue)
        case let list as NSArray: self = .list(list.map { SurfaceProperty($0) })
        case let record as NSDictionary: self = .record(SurfaceProperty.record(record))
        default: self = .other
        }
    }

    static func record(_ values: NSDictionary) -> [String: SurfaceProperty] {
        var record: [String: SurfaceProperty] = [:]
        for (key, value) in values { if let key = key as? String { record[key] = SurfaceProperty(value) } }
        return record
    }
}

@objc(IOSFXLayout)
final class Layout: NSObject {
    private let layout: SurfaceLayout

    @objc(initWithProperties:pageSize:)
    init?(properties: NSDictionary, pageSize: Int) {
        guard let layout = try? SurfaceLayout(SurfaceProperty.record(properties), pageSize: pageSize) else { return nil }
        self.layout = layout
        super.init()
    }

    @objc var width: Int { layout.whole.width }
    @objc var height: Int { layout.whole.height }
    @objc var bytesPerElement: Int { layout.whole.bytesPerElement }
    @objc var bytesPerRow: Int { layout.whole.bytesPerRow }
    @objc var elementWidth: Int { layout.whole.elementWidth }
    @objc var elementHeight: Int { layout.whole.elementHeight }
    @objc var offset: Int { layout.whole.offset }
    @objc var allocationSize: Int { layout.allocationSize }
    @objc var planeCount: Int { layout.planes.count }
    @objc var subsampling: Int { layout.subsampling }
    @objc var pixelFormat: UInt32 { layout.pixelFormat }
    @objc var allowsPixelSizeCasting: Bool { layout.allowsPixelSizeCasting }

    @objc(widthOfPlane:) func width(_ plane: Int) -> Int { layout.grid(at: plane)?.width ?? 0 }
    @objc(heightOfPlane:) func height(_ plane: Int) -> Int { layout.grid(at: plane)?.height ?? 0 }
    @objc(bytesPerElementOfPlane:) func bytesPerElement(_ plane: Int) -> Int { layout.grid(at: plane)?.bytesPerElement ?? 0 }
    @objc(bytesPerRowOfPlane:) func bytesPerRow(_ plane: Int) -> Int { layout.grid(at: plane)?.bytesPerRow ?? 0 }
    @objc(elementWidthOfPlane:) func elementWidth(_ plane: Int) -> Int { layout.grid(at: plane)?.elementWidth ?? 0 }
    @objc(elementHeightOfPlane:) func elementHeight(_ plane: Int) -> Int { layout.grid(at: plane)?.elementHeight ?? 0 }
    @objc(offsetOfPlane:) func offset(_ plane: Int) -> Int { layout.grid(at: plane)?.offset ?? -1 }
    @objc(componentsOfPlane:) func components(_ plane: Int) -> Int { layout.grid(at: plane)?.components.count ?? 0 }

    private func component(_ index: Int, _ plane: Int) -> SurfaceComponent {
        guard let components = layout.grid(at: plane)?.components, components.indices.contains(index) else { return SurfaceComponent() }
        return components[index]
    }

    @objc(nameOfComponent:plane:) func name(_ index: Int, _ plane: Int) -> Int { component(index, plane).name }
    @objc(typeOfComponent:plane:) func type(_ index: Int, _ plane: Int) -> Int { component(index, plane).type }
    @objc(rangeOfComponent:plane:) func range(_ index: Int, _ plane: Int) -> Int { component(index, plane).range }
    @objc(bitDepthOfComponent:plane:) func bitDepth(_ index: Int, _ plane: Int) -> Int { component(index, plane).bitDepth }
    @objc(bitOffsetOfComponent:plane:) func bitOffset(_ index: Int, _ plane: Int) -> Int { component(index, plane).bitOffset }

    @objc(alignmentOf:pageSize:) static func alignment(_ property: String, _ pageSize: Int) -> Int {
        SurfaceLimits.alignment(of: property, pageSize: pageSize)
    }
    @objc(maximumOf:) static func maximum(_ property: String) -> Int { SurfaceLimits.maximum(of: property) }
    @objc(align:for:pageSize:) static func align(_ value: Int, _ property: String, _ pageSize: Int) -> Int {
        SurfaceLimits.align(value, for: property, pageSize: pageSize)
    }
}

/// The caller keeps two threads from using it at once.
@objc(IOSFXLocks)
final class Locks: NSObject {
    private var locks = SurfaceLocks()
    @objc(lock:) func lock(_ options: UInt32) -> Bool { locks.lock(options) }
    @objc(unlock:) func unlock(_ options: UInt32) -> Bool { locks.unlock(options) }
}

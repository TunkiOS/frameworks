// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import HIToolboxPrivate

// HIGeometry.h. HIPoint, HISize and HIRect are Core Graphics' point, size
// and rectangle: two and four CGFloats. HIToolboxPrivate's CoordinateSpaces
// places the spaces; a value whose space it cannot place is left alone.

private func space(_ kind: UInt32, _ object: UnsafeMutableRawPointer?) -> (UInt32, UInt) {
    (kind, UInt(bitPattern: object))
}

private func load(_ pointer: UnsafeMutableRawPointer, _ index: Int) -> Double {
    Double(pointer.load(fromByteOffset: index * MemoryLayout<CGFloat>.stride, as: CGFloat.self))
}

private func store(_ value: Double, _ pointer: UnsafeMutableRawPointer, _ index: Int) {
    pointer.storeBytes(of: CGFloat(value), toByteOffset: index * MemoryLayout<CGFloat>.stride, as: CGFloat.self)
}

@c(HIPointConvert)
public func convertPoint(_ point: UnsafeMutableRawPointer?, _ sourceSpace: UInt32, _ sourceObject: UnsafeMutableRawPointer?,
                         _ destinationSpace: UInt32, _ destinationObject: UnsafeMutableRawPointer?) {
    guard let point, let result = CoordinateSpaces.shared.convert(
        point: (load(point, 0), load(point, 1)),
        from: space(sourceSpace, sourceObject), to: space(destinationSpace, destinationObject)) else { return }
    store(result.x, point, 0)
    store(result.y, point, 1)
}

@c(HISizeConvert)
public func convertSize(_ size: UnsafeMutableRawPointer?, _ sourceSpace: UInt32, _ sourceObject: UnsafeMutableRawPointer?,
                        _ destinationSpace: UInt32, _ destinationObject: UnsafeMutableRawPointer?) {
    guard let size, let result = CoordinateSpaces.shared.convert(
        size: (load(size, 0), load(size, 1)),
        from: space(sourceSpace, sourceObject), to: space(destinationSpace, destinationObject)) else { return }
    store(result.width, size, 0)
    store(result.height, size, 1)
}

@c(HIRectConvert)
public func convertRect(_ rect: UnsafeMutableRawPointer?, _ sourceSpace: UInt32, _ sourceObject: UnsafeMutableRawPointer?,
                        _ destinationSpace: UInt32, _ destinationObject: UnsafeMutableRawPointer?) {
    guard let rect else { return }
    convertPoint(rect, sourceSpace, sourceObject, destinationSpace, destinationObject)
    convertSize(rect + 2 * MemoryLayout<CGFloat>.stride, sourceSpace, sourceObject, destinationSpace, destinationObject)
}
#endif

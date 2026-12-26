import Foundation
@_implementationOnly import OpenGLEngine
import OpenGLPrivate
import Synchronization

/// Texts that programs keep pointers to.
final class Texts: Sendable {
    static let shared = Texts()
    private let known = Mutex<[String: Int]>([:])

    func text(_ text: String) -> UnsafePointer<CChar> {
        UnsafePointer(bitPattern: known.withLock { known in
            if let place = known[text] { return place }
            let place = Int(bitPattern: strdup(text)!)
            known[text] = place
            return place
        })!
    }
}

/// What an error of OpenGL or GLU means, in a few words of English, or nothing for another number.
@_cdecl("gluErrorString") public func utilityErrorString(_ code: UInt32) -> UnsafePointer<CChar>? {
    ErrorText.ofGLU(Int32(truncatingIfNeeded: code)).map(Texts.shared.text)
}

/// The version of GLU, or its extensions, of which there are none.
@_cdecl("gluGetString") public func utilityString(_ name: UInt32) -> UnsafePointer<CChar>? {
    name == 100800 ? Texts.shared.text("1.3 MacOSX") : name == 100801 ? Texts.shared.text("") : nil
}

/// Whether a name is in a list of extensions.
@_cdecl("gluCheckExtension") public func checkExtension(_ name: UnsafePointer<CChar>?, _ list: UnsafePointer<CChar>?) -> UInt8 {
    guard let name, let list else { return 0 }
    let wanted = String(cString: name)
    return String(cString: list).split(separator: " ").contains { $0 == wanted } ? 1 : 0
}

private func multiply(_ matrix: Matrix?, _ context: OpaquePointer?) {
    guard let matrix else { return }
    within(context) { glMultMatrixd(matrix.values) }
}

private func numbers<T>(_ pointer: UnsafePointer<T>, _ count: Int) -> [T] { Array(UnsafeBufferPointer(start: pointer, count: count)) }

/// Has the scene seen from a point toward another one.
@_cdecl("gluLookAt") public func lookAt(_ eyeX: Double, _ eyeY: Double, _ eyeZ: Double, _ x: Double, _ y: Double, _ z: Double, _ upX: Double, _ upY: Double, _ upZ: Double) {
    multiply(.looking(from: [eyeX, eyeY, eyeZ], at: [x, y, z], up: [upX, upY, upZ]), nil)
}
/// `gluLookAt` in a context.
@_cdecl("gluLookAtCTX") public func lookAt(_ context: OpaquePointer?, _ eyeX: Double, _ eyeY: Double, _ eyeZ: Double, _ x: Double, _ y: Double, _ z: Double, _ upX: Double, _ upY: Double, _ upZ: Double) {
    multiply(.looking(from: [eyeX, eyeY, eyeZ], at: [x, y, z], up: [upX, upY, upZ]), context)
}

/// Has a view as wide as an angle, in degrees from the bottom to the top.
@_cdecl("gluPerspective") public func perspective(_ angle: Double, _ aspect: Double, _ near: Double, _ far: Double) {
    multiply(.perspective(fieldOfView: angle, aspect: aspect, near: near, far: far), nil)
}
/// `gluPerspective` in a context.
@_cdecl("gluPerspectiveCTX") public func perspective(_ context: OpaquePointer?, _ angle: Double, _ aspect: Double, _ near: Double, _ far: Double) {
    multiply(.perspective(fieldOfView: angle, aspect: aspect, near: near, far: far), context)
}

/// Has a flat view of a rectangle.
@_cdecl("gluOrtho2D") public func ortho(_ left: Double, _ right: Double, _ bottom: Double, _ top: Double) { ortho(nil, left, right, bottom, top) }
/// `gluOrtho2D` in a context.
@_cdecl("gluOrtho2DCTX") public func ortho(_ context: OpaquePointer?, _ left: Double, _ right: Double, _ bottom: Double, _ top: Double) {
    guard left != right, bottom != top else { return }
    let width = right - left, height = top - bottom
    multiply(Matrix([2 / width, 0, 0, 0, 0, 2 / height, 0, 0, 0, 0, -1, 0, -(right + left) / width, -(top + bottom) / height, 0, 1]), context)
}

/// Has only a small part of the view, around a point of the window, such as the pointer's.
@_cdecl("gluPickMatrix") public func pick(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ view: UnsafePointer<Int32>) {
    multiply(.picking(x: x, y: y, width: width, height: height, view: numbers(view, 4)), nil)
}
/// `gluPickMatrix` in a context.
@_cdecl("gluPickMatrixCTX") public func pick(_ context: OpaquePointer?, _ x: Double, _ y: Double, _ width: Double, _ height: Double, _ view: UnsafePointer<Int32>) {
    multiply(.picking(x: x, y: y, width: width, height: height, view: numbers(view, 4)), context)
}

/// Where a point of the scene is in the window. Gives 0 if it has no place there.
@_cdecl("gluProject") public func project(_ x: Double, _ y: Double, _ z: Double, _ model: UnsafePointer<Double>, _ projection: UnsafePointer<Double>, _ view: UnsafePointer<Int32>, _ outX: UnsafeMutablePointer<Double>, _ outY: UnsafeMutablePointer<Double>, _ outZ: UnsafeMutablePointer<Double>) -> Int32 {
    guard let place = Projection(model: numbers(model, 16), projection: numbers(projection, 16), view: numbers(view, 4)).window([x, y, z]) else { return 0 }
    (outX.pointee, outY.pointee, outZ.pointee) = (place[0], place[1], place[2])
    return 1
}

/// Which point of the scene is at a place in the window. Gives 0 if the matrices can't be undone.
@_cdecl("gluUnProject") public func unproject(_ x: Double, _ y: Double, _ z: Double, _ model: UnsafePointer<Double>, _ projection: UnsafePointer<Double>, _ view: UnsafePointer<Int32>, _ outX: UnsafeMutablePointer<Double>, _ outY: UnsafeMutablePointer<Double>, _ outZ: UnsafeMutablePointer<Double>) -> Int32 {
    guard let point = Projection(model: numbers(model, 16), projection: numbers(projection, 16), view: numbers(view, 4)).scene([x, y, z]) else { return 0 }
    (outX.pointee, outY.pointee, outZ.pointee) = (point[0] / point[3], point[1] / point[3], point[2] / point[3])
    return 1
}

/// `gluUnProject` for a clip coordinate and a depth range of one's own. The point isn't divided by its fourth coordinate.
@_cdecl("gluUnProject4") public func unproject(_ x: Double, _ y: Double, _ z: Double, _ clipW: Double, _ model: UnsafePointer<Double>, _ projection: UnsafePointer<Double>, _ view: UnsafePointer<Int32>, _ near: Double, _ far: Double, _ outX: UnsafeMutablePointer<Double>, _ outY: UnsafeMutablePointer<Double>, _ outZ: UnsafeMutablePointer<Double>, _ outW: UnsafeMutablePointer<Double>) -> Int32 {
    let all = Projection(model: numbers(model, 16), projection: numbers(projection, 16), view: numbers(view, 4))
    guard let point = all.scene([x, y, z], w: clipW, near: near, far: far) else { return 0 }
    (outX.pointee, outY.pointee, outZ.pointee, outW.pointee) = (point[0], point[1], point[2], point[3])
    return 1
}

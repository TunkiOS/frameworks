@_implementationOnly import OpenGLEngine
import OpenGLPrivate

/// A function of a program whose kind depends on what it is for.
typealias Callback = @convention(c) () -> Void

func call(_ callback: Callback?, error: Int32) {
    guard let callback else { return }
    unsafeBitCast(callback, to: (@convention(c) (UInt32) -> Void).self)(UInt32(bitPattern: error))
}

/// What a `GLUquadric` points to.
private final class QuadricObject {
    var quadric = Quadric()
    var error: Callback?

    static func at(_ object: UnsafeRawPointer?) -> QuadricObject? {
        object.map { Unmanaged<QuadricObject>.fromOpaque($0).takeUnretainedValue() }
    }
}

/// Makes the settings for spheres, cylinders and disks.
@_cdecl("gluNewQuadric") public func newQuadric() -> UnsafeMutableRawPointer? { Unmanaged.passRetained(QuadricObject()).toOpaque() }
/// `gluNewQuadric` for a context.
@_cdecl("gluNewQuadricCTX") public func newQuadric(_ context: OpaquePointer?) -> UnsafeMutableRawPointer? { newQuadric() }

/// Gives up the settings.
@_cdecl("gluDeleteQuadric") public func deleteQuadric(_ object: UnsafeRawPointer?) {
    if let object { Unmanaged<QuadricObject>.fromOpaque(object).release() }
}

/// Has a function called with each error.
@_cdecl("gluQuadricCallback") public func quadricCallback(_ object: UnsafeRawPointer?, _ which: UInt32, _ callback: (@convention(c) () -> Void)?) {
    guard let object = QuadricObject.at(object) else { return }
    if which == 100103 { object.error = callback } else { call(object.error, error: UtilityError.enumerant.rawValue) }
}

private func set<T: RawRepresentable<Int32>>(_ object: UnsafeRawPointer?, _ value: UInt32, _ path: WritableKeyPath<Quadric, T>) {
    guard let object = QuadricObject.at(object) else { return }
    guard let value = T(rawValue: Int32(truncatingIfNeeded: value)) else { return call(object.error, error: UtilityError.enumerant.rawValue) }
    object.quadric[keyPath: path] = value
}

/// Draws shapes as faces, lines, outlines or points.
@_cdecl("gluQuadricDrawStyle") public func quadricDrawStyle(_ object: UnsafeRawPointer?, _ style: UInt32) { set(object, style, \.style) }

/// Gives shapes a normal for each corner, for each face, or none.
@_cdecl("gluQuadricNormals") public func quadricNormals(_ object: UnsafeRawPointer?, _ normals: UInt32) { set(object, normals, \.normals) }

/// Has the front of shapes on the outside or the inside.
@_cdecl("gluQuadricOrientation") public func quadricOrientation(_ object: UnsafeRawPointer?, _ orientation: UInt32) {
    guard let object = QuadricObject.at(object) else { return }
    guard orientation == 100020 || orientation == 100021 else { return call(object.error, error: UtilityError.enumerant.rawValue) }
    object.quadric.isOutside = orientation == 100020
}

/// Gives shapes texture coordinates or not.
@_cdecl("gluQuadricTexture") public func quadricTexture(_ object: UnsafeRawPointer?, _ hasTexture: UInt8) {
    QuadricObject.at(object)?.quadric.hasTexture = hasTexture != 0
}

private func draw(_ object: UnsafeRawPointer?, _ context: OpaquePointer?, _ shape: (Quadric) -> [Primitive]?) {
    guard let object = QuadricObject.at(object) else { return }
    guard let shape = shape(object.quadric) else { return call(object.error, error: UtilityError.value.rawValue) }
    within(context) {
        for primitive in shape {
            glBegin(primitive.mode.rawValue)
            for corner in primitive.corners {
                if let normal = corner.normal { glNormal3dv(normal) }
                if let texture = corner.texture { glTexCoord4dv(texture + [0, 1]) }
                glVertex3dv(corner.place)
            }
            glEnd()
        }
    }
}

/// Draws a sphere around the origin.
@_cdecl("gluSphere") public func sphere(_ object: UnsafeRawPointer?, _ radius: Double, _ slices: Int32, _ stacks: Int32) { sphere(nil, object, radius, slices, stacks) }
/// `gluSphere` in a context.
@_cdecl("gluSphereCTX") public func sphere(_ context: OpaquePointer?, _ object: UnsafeRawPointer?, _ radius: Double, _ slices: Int32, _ stacks: Int32) {
    draw(object, context) { $0.sphere(radius: radius, slices: Int(slices), stacks: Int(stacks)) }
}

/// Draws a cylinder or a cone that stands on the origin along z.
@_cdecl("gluCylinder") public func cylinder(_ object: UnsafeRawPointer?, _ base: Double, _ top: Double, _ height: Double, _ slices: Int32, _ stacks: Int32) { cylinder(nil, object, base, top, height, slices, stacks) }
/// `gluCylinder` in a context.
@_cdecl("gluCylinderCTX") public func cylinder(_ context: OpaquePointer?, _ object: UnsafeRawPointer?, _ base: Double, _ top: Double, _ height: Double, _ slices: Int32, _ stacks: Int32) {
    draw(object, context) { $0.cylinder(base: base, top: top, height: height, slices: Int(slices), stacks: Int(stacks)) }
}

/// Draws a disk around the origin, which can have a hole.
@_cdecl("gluDisk") public func disk(_ object: UnsafeRawPointer?, _ inner: Double, _ outer: Double, _ slices: Int32, _ loops: Int32) { disk(nil, object, inner, outer, slices, loops) }
/// `gluDisk` in a context.
@_cdecl("gluDiskCTX") public func disk(_ context: OpaquePointer?, _ object: UnsafeRawPointer?, _ inner: Double, _ outer: Double, _ slices: Int32, _ loops: Int32) {
    draw(object, context) { $0.disk(inner: inner, outer: outer, slices: Int(slices), loops: Int(loops)) }
}

/// Draws a part of a disk, from an angle on, in degrees from +y toward +x.
@_cdecl("gluPartialDisk") public func partialDisk(_ object: UnsafeRawPointer?, _ inner: Double, _ outer: Double, _ slices: Int32, _ loops: Int32, _ start: Double, _ sweep: Double) {
    partialDisk(nil, object, inner, outer, slices, loops, start, sweep)
}
/// `gluPartialDisk` in a context.
@_cdecl("gluPartialDiskCTX") public func partialDisk(_ context: OpaquePointer?, _ object: UnsafeRawPointer?, _ inner: Double, _ outer: Double, _ slices: Int32, _ loops: Int32, _ start: Double, _ sweep: Double) {
    draw(object, context) { $0.disk(inner: inner, outer: outer, slices: Int(slices), loops: Int(loops), start: start, sweep: sweep) }
}

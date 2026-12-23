import Foundation
import GLKitPrivate
import ModelIO

// GLKit's functions about vectors, matrices and quaternions that aren't inline.

/// A C vector, matrix or quaternion, all of which are nothing but floats.
protocol Floats { init() }
extension GLKVector2: Floats {}
extension GLKVector3: Floats {}
extension GLKVector4: Floats {}
extension GLKMatrix2: Floats {}
extension GLKMatrix3: Floats {}
extension GLKMatrix4: Floats {}
extension GLKQuaternion: Floats {}

extension Floats {
    init(_ values: [Float]) {
        self.init()
        withUnsafeMutableBytes(of: &self) { target in values.withUnsafeBytes { target.copyMemory(from: UnsafeRawBufferPointer(rebasing: $0.prefix(target.count))) } }
    }

    init(_ values: [Double]) { self.init(values.map(Float.init)) }

    var floats: [Float] { withUnsafeBytes(of: self) { Array($0.bindMemory(to: Float.self)) } }
    var doubles: [Double] { floats.map(Double.init) }
}

extension Rotation {
    init(_ quaternion: GLKQuaternion) {
        let parts = quaternion.doubles
        self.init(parts[0], parts[1], parts[2], parts[3])
    }
}

extension GLKQuaternion {
    init(_ rotation: Rotation) { self.init([rotation.x, rotation.y, rotation.z, rotation.w]) }
}

/// The inverse, or the identity for a matrix that has none.
private func inverse(_ matrix: Matrix, _ isInvertible: UnsafeMutablePointer<Bool>?) -> Matrix {
    let inverse = matrix.inverse
    isInvertible?.pointee = inverse != nil
    return inverse ?? .identity(matrix.size)
}

@_cdecl("GLKMatrix3Invert") @implementation
public func GLKMatrix3Invert(_ matrix: GLKMatrix3, _ isInvertible: UnsafeMutablePointer<Bool>!) -> GLKMatrix3 {
    GLKMatrix3(inverse(Matrix(size: 3, matrix.floats), isInvertible).floats)
}

@_cdecl("GLKMatrix3InvertAndTranspose") @implementation
public func GLKMatrix3InvertAndTranspose(_ matrix: GLKMatrix3, _ isInvertible: UnsafeMutablePointer<Bool>!) -> GLKMatrix3 {
    GLKMatrix3(inverse(Matrix(size: 3, matrix.floats), isInvertible).transposed.floats)
}

@_cdecl("GLKMatrix4Invert") @implementation
public func GLKMatrix4Invert(_ matrix: GLKMatrix4, _ isInvertible: UnsafeMutablePointer<Bool>?) -> GLKMatrix4 {
    GLKMatrix4(inverse(Matrix(size: 4, matrix.floats), isInvertible).floats)
}

@_cdecl("GLKMatrix4InvertAndTranspose") @implementation
public func GLKMatrix4InvertAndTranspose(_ matrix: GLKMatrix4, _ isInvertible: UnsafeMutablePointer<Bool>?) -> GLKMatrix4 {
    GLKMatrix4(inverse(Matrix(size: 4, matrix.floats), isInvertible).transposed.floats)
}

/// The four numbers of a viewport.
private func numbers(_ viewport: UnsafeMutablePointer<Int32>) -> [Double] { (0..<4).map { Double(viewport[$0]) } }

@_cdecl("GLKMathProject") @implementation
public func GLKMathProject(_ object: GLKVector3, _ model: GLKMatrix4, _ projection: GLKMatrix4, _ viewport: UnsafeMutablePointer<Int32>) -> GLKVector3 {
    GLKVector3(Projection.project(object.doubles, model: Matrix(size: 4, model.floats), projection: Matrix(size: 4, projection.floats),
                                  viewport: numbers(viewport)))
}

@_cdecl("GLKMathUnproject") @implementation
public func GLKMathUnproject(_ window: GLKVector3, _ model: GLKMatrix4, _ projection: GLKMatrix4, _ viewport: UnsafeMutablePointer<Int32>,
                             _ success: UnsafeMutablePointer<Bool>?) -> GLKVector3 {
    let scene = Projection.unproject(window.doubles, model: Matrix(size: 4, model.floats), projection: Matrix(size: 4, projection.floats),
                                     viewport: numbers(viewport))
    success?.pointee = scene != nil
    return GLKVector3(scene ?? [0, 0, 0])
}

@_cdecl("GLKQuaternionMakeWithMatrix3") @implementation
public func GLKQuaternionMakeWithMatrix3(_ matrix: GLKMatrix3) -> GLKQuaternion {
    GLKQuaternion(Rotation(Matrix(size: 3, matrix.floats)))
}

@_cdecl("GLKQuaternionMakeWithMatrix4") @implementation
public func GLKQuaternionMakeWithMatrix4(_ matrix: GLKMatrix4) -> GLKQuaternion {
    GLKQuaternion(Rotation(Matrix(size: 4, matrix.floats).corner(3)))
}

@_cdecl("GLKQuaternionAngle") @implementation
public func GLKQuaternionAngle(_ quaternion: GLKQuaternion) -> Float { Float(Rotation(quaternion).angle) }

@_cdecl("GLKQuaternionAxis") @implementation
public func GLKQuaternionAxis(_ quaternion: GLKQuaternion) -> GLKVector3 { GLKVector3(Rotation(quaternion).axis) }

@_cdecl("GLKQuaternionSlerp") @implementation
public func GLKQuaternionSlerp(_ quaternionStart: GLKQuaternion, _ quaternionEnd: GLKQuaternion, _ t: Float) -> GLKQuaternion {
    GLKQuaternion(Rotation(quaternionStart).interpolated(to: Rotation(quaternionEnd), Double(t)))
}

@_cdecl("GLKQuaternionRotateVector3Array") @implementation
public func GLKQuaternionRotateVector3Array(_ quaternion: GLKQuaternion, _ vectors: UnsafeMutablePointer<GLKVector3>, _ vectorCount: Int) {
    let rotation = Rotation(quaternion)
    for index in 0..<vectorCount { vectors[index] = GLKVector3(rotation.turn(vectors[index].doubles)) }
}

@_cdecl("GLKQuaternionRotateVector4Array") @implementation
public func GLKQuaternionRotateVector4Array(_ quaternion: GLKQuaternion, _ vectors: UnsafeMutablePointer<GLKVector4>, _ vectorCount: Int) {
    let rotation = Rotation(quaternion)
    for index in 0..<vectorCount {
        let vector = vectors[index].doubles
        vectors[index] = GLKVector4(rotation.turn(vector) + [vector[3]])
    }
}

// MARK: Strings

@_cdecl("NSStringFromGLKVector2") @implementation
public func NSStringFromGLKVector2(_ vector: GLKVector2) -> String { Description.vector(vector.floats) }

@_cdecl("NSStringFromGLKVector3") @implementation
public func NSStringFromGLKVector3(_ vector: GLKVector3) -> String { Description.vector(vector.floats) }

@_cdecl("NSStringFromGLKVector4") @implementation
public func NSStringFromGLKVector4(_ vector: GLKVector4) -> String { Description.vector(vector.floats) }

@_cdecl("NSStringFromGLKQuaternion") @implementation
public func NSStringFromGLKQuaternion(_ quaternion: GLKQuaternion) -> String { Description.quaternion(quaternion.floats) }

@_cdecl("NSStringFromGLKMatrix2") @implementation
public func NSStringFromGLKMatrix2(_ matrix: GLKMatrix2) -> String { Description.matrix(matrix.floats, size: 2) }

@_cdecl("NSStringFromGLKMatrix3") @implementation
public func NSStringFromGLKMatrix3(_ matrix: GLKMatrix3) -> String { Description.matrix(matrix.floats, size: 3) }

@_cdecl("NSStringFromGLKMatrix4") @implementation
public func NSStringFromGLKMatrix4(_ matrix: GLKMatrix4) -> String { Description.matrix(matrix.floats, size: 4) }

// MARK: Vertex formats

@_cdecl("GLKVertexAttributeParametersFromModelIO") @implementation
public func GLKVertexAttributeParametersFromModelIO(_ vertexFormat: MDLVertexFormat) -> GLKVertexAttributeParameters {
    let parameters = VertexParameters(modelIO: vertexFormat.rawValue)
    return GLKVertexAttributeParameters(type: parameters.type, size: parameters.size, normalized: parameters.isNormalized ? 1 : 0)
}

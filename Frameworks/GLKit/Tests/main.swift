import GLKit
import ImageIO
#if os(macOS)
import AppKit
import OpenGL.GL3
#else
import OpenGLES.ES3
import UIKit
#endif
import UniformTypeIdentifiers

// The expected values were recorded from Apple's GLKit on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
/// The error a call ends with.
func failure(_ body: () throws -> Void) -> NSError? {
    do { try body() } catch { return error as NSError }
    return nil
}
func floats<T>(_ value: T) -> [Float] { withUnsafeBytes(of: value) { Array($0.bindMemory(to: Float.self)) } }
func isNear<T>(_ value: T, _ expected: [Float]) -> Bool {
    let numbers = floats(value)
    return numbers.count == expected.count && zip(numbers, expected).allSatisfy { abs($0 - $1) <= 2e-5 * max(1, abs($1)) }
}
func matrix4(_ values: [Float]) -> GLKMatrix4 {
    var matrix = GLKMatrix4()
    withUnsafeMutableBytes(of: &matrix) { target in values.withUnsafeBytes { target.copyMemory(from: $0) } }
    return matrix
}
func matrix3(_ values: [Float]) -> GLKMatrix3 {
    var matrix = GLKMatrix3()
    withUnsafeMutableBytes(of: &matrix) { target in values.withUnsafeBytes { target.copyMemory(from: $0) } }
    return matrix
}

func testMath() {
    check(floats(GLKMatrix4Identity) == [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1], "identity of 4")
    check(floats(GLKMatrix3Identity) == [1, 0, 0, 0, 1, 0, 0, 0, 1] && floats(GLKQuaternionIdentity) == [0, 0, 0, 1], "identities")

    var isInvertible = false
    let matrix = matrix4([2, 0, 0, 0, 0, 3, 1, 0, 0, 0, 4, 0, 5, 6, 7, 1])
    check(isNear(GLKMatrix4Invert(matrix, &isInvertible), [0.5, 0, 0, 0, 0, 1 / 3, -1 / 12, 0, 0, 0, 0.25, 0, -2.5, -2, -1.25, 1]) && isInvertible, "inverse")
    check(isNear(GLKMatrix4InvertAndTranspose(matrix, nil), [0.5, 0, 0, -2.5, 0, 1 / 3, 0, -2, 0, -1 / 12, 0.25, -1.25, 0, 0, 0, 1]), "transposed")
    check(isNear(GLKMatrix3Invert(matrix3([2, 0, 0, 0, 3, 1, 5, 6, 1]), &isInvertible), [0.5, 0, 0, -5 / 6, -1 / 3, 1 / 3, 2.5, 2, -1]), "inverse of 3")
    check(floats(GLKMatrix4Invert(GLKMatrix4(), &isInvertible)) == floats(GLKMatrix4Identity) && !isInvertible, "no inverse")
    check(floats(GLKMatrix3InvertAndTranspose(GLKMatrix3(), &isInvertible)) == floats(GLKMatrix3Identity) && !isInvertible, "no inverse of 3")

    let perspective = matrix4([1.5, 0, 0, 0, 0, 2, 0, 0, 0, 0, -1.2, -1, 0, 0, -2.2, 0])
    var viewport: [Int32] = [10, 20, 300, 200]
    let window = GLKMathProject(GLKVector3(v: (1, 2, -3)), matrix, perspective, &viewport)
    check(isNear(window, [685, 920, 0.73333335]), "project")
    var isDone = false
    check(isNear(GLKMathUnproject(window, matrix, perspective, &viewport, &isDone), [1, 2, -3]) && isDone, "unproject")
    _ = GLKMathUnproject(window, GLKMatrix4(), perspective, &viewport, &isDone)
    check(!isDone, "what can't be unprojected")

    let half = Float(0.5).squareRoot()
    let quarter = GLKQuaternion(q: (half, 0, 0, half)), other = GLKQuaternion(q: (0, 0, half, -half))
    check(isNear(GLKQuaternionAngle(quarter), [.pi / 2]) && isNear(GLKQuaternionAxis(quarter), [1, 0, 0]), "angle and axis")
    check(isNear(GLKQuaternionSlerp(quarter, other, 0.25), [0.57735026, 0, -0.21132487, 0.7886751]), "slerp takes the shorter way")
    check(isNear(GLKQuaternionMakeWithMatrix3(matrix3([0, 1, 0, -1, 0, 0, 0, 0, 1])), [0, 0, half, half]), "from a matrix")
    check(isNear(GLKQuaternionMakeWithMatrix4(matrix4([0, 1, 0, 9, -1, 0, 0, 9, 0, 0, 1, 9, 9, 9, 9, 9])), [0, 0, half, half]), "from a matrix of 4")
    var vectors = [GLKVector3(v: (1, 2, 3)), GLKVector3(v: (0, 0, 1))]
    GLKQuaternionRotateVector3Array(quarter, &vectors, 2)
    check(isNear(vectors[0], [1, -3, 2]) && isNear(vectors[1], [0, -1, 0]), "rotate")
    var points = [GLKVector4(v: (1, 2, 3, 7))]
    GLKQuaternionRotateVector4Array(quarter, &points, 1)
    check(isNear(points[0], [1, -3, 2, 7]), "rotate and keep the last one")

    check(NSStringFromGLKVector2(GLKVector2(v: (1, 2.5))) == "{1, 2.5}" && NSStringFromGLKVector3(GLKVector3(v: (1, -0.1, 1e10))) == "{1, -0.1, 1e+10}", "strings")
    check(NSStringFromGLKVector4(GLKVector4(v: (1, 2, 3, 4))) == "{1, 2, 3, 4}", "string of 4")
    check(NSStringFromGLKQuaternion(GLKQuaternion(q: (1, 2, 3, 4))) == "{{1, 2, 3}, 4}", "string of a quaternion")
    check(NSStringFromGLKMatrix2(GLKMatrix2(m: (1, 2, 3, 4))) == "{{1, 2}, {3, 4}}", "string of a matrix")
    check(NSStringFromGLKMatrix3(GLKMatrix3Identity) == "{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}", "string of 3 columns")
    check(NSStringFromGLKMatrix4(GLKMatrix4Identity) == "{{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}}", "string of 4 columns")

    let parameters = GLKVertexAttributeParametersFromModelIO(.uChar4Normalized)
    check(parameters.type == GLenum(GL_UNSIGNED_BYTE) && parameters.size == 4 && parameters.normalized == 1, "vertex format")
    check(GLKVertexAttributeParametersFromModelIO(.float3).type == GLenum(GL_FLOAT), "floats")
}

func testMatrixStack() {
    let stack = GLKMatrixStackCreate(nil)!.takeRetainedValue()
    check(CFGetTypeID(stack) == GLKMatrixStackGetTypeID(), "type")
    GLKMatrixStackPop(stack)
    check(GLKMatrixStackSize(stack) == 1 && floats(GLKMatrixStackGetMatrix4(stack)) == floats(GLKMatrix4Identity), "the last one stays")
    GLKMatrixStackTranslate(stack, 1, 2, 3)
    GLKMatrixStackPush(stack)
    GLKMatrixStackScale(stack, 2, 3, 4)
    check(GLKMatrixStackSize(stack) == 2 && floats(GLKMatrixStackGetMatrix4(stack)) == [2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 4, 0, 1, 2, 3, 1], "scale")
    check(floats(GLKMatrixStackGetMatrix3(stack)) == [2, 0, 0, 0, 3, 0, 0, 0, 4] && floats(GLKMatrixStackGetMatrix2(stack)) == [2, 0, 0, 3], "corners")
    check(isNear(GLKMatrixStackGetMatrix4Inverse(stack), [0.5, 0, 0, 0, 0, 1 / 3, 0, 0, 0, 0, 0.25, 0, -0.5, -2 / 3, -0.75, 1]), "inverse")
    check(isNear(GLKMatrixStackGetMatrix4InverseTranspose(stack), [0.5, 0, 0, -0.5, 0, 1 / 3, 0, -2 / 3, 0, 0, 0.25, -0.75, 0, 0, 0, 1]), "transposed")
    check(isNear(GLKMatrixStackGetMatrix3Inverse(stack), [0.5, 0, 0, 0, 1 / 3, 0, 0, 0, 0.25]), "inverse of 3")
    check(isNear(GLKMatrixStackGetMatrix3InverseTranspose(stack), [0.5, 0, 0, 0, 1 / 3, 0, 0, 0, 0.25]), "transposed 3")
    GLKMatrixStackRotate(stack, 0.5, 1, 2, 3)
    check(isNear(GLKMatrixStackGetMatrix4(stack), [1.7726533, 1.2056513, -0.92012566, 0, -0.7338147, 2.7376769, 0.72238594, 0,
                                                   0.5649921, -0.22700174, 3.8251178, 0, 1, 2, 3, 1]), "rotate")
    GLKMatrixStackRotateX(stack, 0.5)
    GLKMatrixStackRotateY(stack, 0.5)
    GLKMatrixStackRotateZ(stack, 0.5)
    check(isNear(GLKMatrixStackGetMatrix4(stack), [0.82970095, 2.6642318, -0.7921387, 0, -0.87842584, 1.1581886, 3.2448049, 0,
                                                   1.5937265, -0.7486435, 2.2008538, 0, 1, 2, 3, 1]), "rotate around x, y and z")
    GLKMatrixStackPop(stack)
    check(floats(GLKMatrixStackGetMatrix4(stack)) == [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 2, 3, 1], "pop")

    GLKMatrixStackLoadMatrix4(stack, matrix4((1...16).map { Float($0) }))
    let other = GLKMatrixStackCreate(nil)!.takeRetainedValue()
    GLKMatrixStackPush(other)
    GLKMatrixStackScale(other, 2, 2, 2)
    GLKMatrixStackMultiplyMatrixStack(stack, other)
    check(floats(GLKMatrixStackGetMatrix4(stack)) == [2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 13, 14, 15, 16], "multiply")
    check(GLKMatrixStackSize(stack) == 1 && GLKMatrixStackSize(other) == 2, "sizes")
    GLKMatrixStackLoadMatrix4(stack, GLKMatrix4Identity)
    GLKMatrixStackTranslateWithVector4(stack, GLKVector4(v: (1, 2, 3, 9)))
    GLKMatrixStackScaleWithVector4(stack, GLKVector4(v: (1, 2, 3, 9)))
    GLKMatrixStackRotateWithVector4(stack, 1, GLKVector4(v: (0, 1, 0, 9)))
    GLKMatrixStackTranslateWithVector3(stack, GLKVector3(v: (1, 2, 3)))
    GLKMatrixStackScaleWithVector3(stack, GLKVector3(v: (1, 2, 3)))
    GLKMatrixStackRotateWithVector3(stack, 1, GLKVector3(v: (0, 1, 0)))
    check(isNear(GLKMatrixStackGetMatrix4(stack), [-1.8322935, 0, -5.4557843, 0, 0, 4, 0, 0, 1.8185947, 0, 0.5031188, 0, 4.0647154, 6, 5.3383074, 1]), "with vectors")
}

/// A picture whose bytes count up by 3 from 100.
func picture(_ width: Int, _ height: Int, channels: Int = 4, bits: Int = 8, _ information: UInt32 = CGImageAlphaInfo.last.rawValue, bytes: [UInt8]? = nil) -> CGImage {
    let row = width * channels * bits / 8, space = channels < 3 ? CGColorSpace.genericGrayGamma2_2 : CGColorSpace.sRGB
    let bytes = bytes ?? (0..<row * height).map { UInt8(($0 * 3 + 100) % 256) }
    return CGImage(width: width, height: height, bitsPerComponent: bits, bitsPerPixel: channels * bits, bytesPerRow: row, space: CGColorSpace(name: space)!,
                   bitmapInfo: CGBitmapInfo(rawValue: information), provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                   shouldInterpolate: false, intent: .defaultIntent)!
}
func png(_ image: CGImage) -> Data {
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    check(CGImageDestinationFinalize(destination), "a PNG file")
    return data as Data
}
let color = png(picture(2, 2))

#if os(macOS)
/// The texels of a texture's level or face, as red, green, blue and alpha.
func texels(_ texture: GLKTextureInfo, face: Int = 0) -> [UInt8] {
    let isCube = texture.target == GLenum(GL_TEXTURE_CUBE_MAP)
    var bytes = [UInt8](repeating: 0, count: Int(texture.width * texture.height) * 4)
    glPixelStorei(GLenum(GL_PACK_ALIGNMENT), 1)
    glBindTexture(texture.target, texture.name)
    glGetTexImage(isCube ? GLenum(GL_TEXTURE_CUBE_MAP_POSITIVE_X) + GLenum(face) : texture.target, 0, GLenum(GL_RGBA), GLenum(GL_UNSIGNED_BYTE), &bytes)
    return bytes
}
func format(_ texture: GLKTextureInfo) -> GLint {
    var format: GLint = 0
    glBindTexture(texture.target, texture.name)
    glGetTexLevelParameteriv(texture.target, 0, GLenum(GL_TEXTURE_INTERNAL_FORMAT), &format)
    return format
}
func parameter(_ texture: GLKTextureInfo, _ name: Int32) -> GLint {
    var value: GLint = 0
    glBindTexture(texture.target, texture.name)
    glGetTexParameteriv(texture.target, GLenum(name), &value)
    return value
}

let counting: [UInt8] = [100, 103, 106, 109, 112, 115, 118, 121, 124, 127, 130, 133, 136, 139, 142, 145]

func testTextures() throws {
    let texture = try GLKTextureLoader.texture(withContentsOf: color)
    check(texture.name != 0 && texture.target == GLenum(GL_TEXTURE_2D) && texture.width == 2 && texture.height == 2, "texture")
    check(texture.depth == 1 && texture.arrayLength == 1 && !texture.containsMipmaps && texture.mimapLevelCount == 1, "one level")
    check(texture.alphaState == .nonPremultiplied && texture.textureOrigin == .topLeft, "states")
    check(texels(texture) == counting && format(texture) == GL_RGBA8, "texels")
    check(parameter(texture, GL_TEXTURE_MIN_FILTER) == GL_LINEAR && parameter(texture, GL_TEXTURE_MAG_FILTER) == GL_LINEAR, "filters")
    check(parameter(texture, GL_TEXTURE_WRAP_S) == GL_CLAMP_TO_EDGE && parameter(texture, GL_TEXTURE_WRAP_T) == GL_CLAMP_TO_EDGE, "wrapping")
    check((texture.copy() as AnyObject) === texture, "copy")

    let multiplied = try GLKTextureLoader.texture(withContentsOf: color, options: [GLKTextureLoaderApplyPremultiplication: true])
    check(multiplied.alphaState == .premultiplied && texels(multiplied) == [43, 44, 45, 109, 53, 55, 56, 121, 65, 66, 68, 133, 77, 79, 81, 145], "premultiplied")
    check(format(try GLKTextureLoader.texture(withContentsOf: color, options: [GLKTextureLoaderSRGB: true])) == GL_SRGB8_ALPHA8, "sRGB")

    let opaque = try GLKTextureLoader.texture(withContentsOf: png(picture(2, 2, channels: 3, CGImageAlphaInfo.none.rawValue)))
    check(opaque.alphaState == .none && format(opaque) == GL_RGB8 && Array(texels(opaque)[..<8]) == [100, 103, 106, 255, 109, 112, 115, 255], "opaque")
    let gray = png(picture(3, 5, channels: 1, CGImageAlphaInfo.none.rawValue))
    check(format(try GLKTextureLoader.texture(withContentsOf: gray)) == GL_R8, "gray")
    check(failure { _ = try GLKTextureLoader.texture(withContentsOf: gray, options: [GLKTextureLoaderSRGB: true]) }?.code == 18, "gray isn't sRGB")
    check(format(try GLKTextureLoader.texture(withContentsOf: png(picture(2, 2, channels: 2)))) == GL_RG8, "gray with alpha")
    check(format(try GLKTextureLoader.texture(withContentsOf: png(picture(2, 2, bits: 16)))) == GL_RGBA16, "16 bits")
}

func testBinding() throws {
    let texture = try GLKTextureLoader.texture(withContentsOf: color)
    var bound: GLint = 0
    glGetIntegerv(GLenum(GL_TEXTURE_BINDING_2D), &bound)
    check(bound == GLint(texture.name), "the new texture is bound")
}

func testOrigin() throws {
    let texture = try GLKTextureLoader.texture(withContentsOf: color, options: [GLKTextureLoaderOriginBottomLeft: true])
    check(texels(texture) == Array(counting[8...] + counting[..<8]) && texture.textureOrigin == .topLeft, "turned around")
}

func testMipmaps() throws {
    for (width, height, levels) in [(1, 1, 0), (2, 2, 1), (3, 5, 2), (8, 2, 3)] as [(Int, Int, GLuint)] {
        let texture = try GLKTextureLoader.texture(withContentsOf: png(picture(width, height)), options: [GLKTextureLoaderGenerateMipmaps: true])
        check(texture.containsMipmaps && texture.mimapLevelCount == levels, "levels of \(width) x \(height)")
        check(parameter(texture, GL_TEXTURE_MIN_FILTER) == GL_LINEAR_MIPMAP_LINEAR, "filter")
    }
}

func testImages() throws {
    let blueFirst = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    let texture = try GLKTextureLoader.texture(with: picture(2, 1, blueFirst, bytes: [10, 20, 30, 255, 1, 2, 3, 100]))
    check(texels(texture) == [30, 20, 10, 255, 3, 2, 1, 100] && texture.alphaState == .nonPremultiplied, "image")
}

func testCubes(_ files: (String, CGImage) -> String) throws {
    for (width, height) in [(2, 12), (12, 2)] {
        let cube = try GLKTextureLoader.cubeMap(withContentsOfFile: files("strip\(width)", picture(width, height)))
        check(cube.target == GLenum(GL_TEXTURE_CUBE_MAP) && cube.width == 2 && cube.height == 2, "cube")
        check(texels(cube)[..<8] == counting[..<8], "first face")
        check(texels(cube, face: 1)[0] == UInt8((100 + 3 * (height > width ? 16 : 8)) % 256), "second face")
    }
    let faces = (0..<6).map { files("face\($0)", picture(2, 2, bytes: [UInt8](repeating: UInt8($0 * 10 + 1), count: 16))) }
    let cube = try GLKTextureLoader.cubeMap(withContentsOfFiles: faces)
    check((0..<6).allSatisfy { texels(cube, face: $0)[0] == UInt8($0 * 10 + 1) }, "six files")
    check(try GLKTextureLoader.cubeMap(withContentsOfFiles: faces.map { URL(fileURLWithPath: $0) }).width == 2, "six URLs")
    check(failure { _ = try GLKTextureLoader.cubeMap(withContentsOfFiles: Array(faces[..<5])) }?.code == 6, "five files")
    check(failure { _ = try GLKTextureLoader.cubeMap(withContentsOfFiles: faces[..<5] + ["/there is no such.png"]) }?.code == 0, "a missing file")
    check(failure { _ = try GLKTextureLoader.cubeMap(withContentsOfFile: faces[0]) }?.code == 9, "no six squares")
    let sizes = failure { _ = try GLKTextureLoader.cubeMap(withContentsOfFiles: faces[..<5] + [files("tall", picture(2, 12))]) }
    check(sizes?.code == 8 && sizes?.userInfo[GLKTextureLoaderGLErrorKey] != nil, "other sizes")
}

func testErrors() {
    let damaged = failure { _ = try GLKTextureLoader.texture(withContentsOf: Data([1, 2, 3])) }
    check(damaged?.domain == GLKTextureLoaderErrorDomain && damaged?.code == 12 && damaged?.userInfo[GLKTextureLoaderErrorKey] != nil, "damaged")
    check(failure { _ = try GLKTextureLoader.texture(withContentsOfFile: "/there is no such.png") }?.code == 0, "no file")
    check(failure { _ = try GLKTextureLoader.texture(withContentsOf: URL(fileURLWithPath: "/there is no such.png")) }?.code == 0, "no file at a URL")
    check(failure { _ = try GLKTextureLoader.texture(withName: "there is no such", scaleFactor: 1, bundle: nil) }?.code == 0, "no name")
}

func testWithoutWaiting(_ context: NSOpenGLContext, _ file: String) {
    let loader = GLKTextureLoader(share: context)
    var calls = 0, texture: GLKTextureInfo?
    loader.texture(withContentsOfFile: file, options: nil, queue: nil) { made, error in
        check(Thread.isMainThread && error == nil, "on the main queue")
        texture = made
        calls += 1
    }
    loader.texture(withContentsOfFile: "/there is no such.png", options: nil, queue: .main) { made, error in
        check(made == nil && (error as NSError?)?.code == 0, "a failure")
        calls += 1
    }
    let end = Date(timeIntervalSinceNow: 60)
    while calls < 2, Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
    check(calls == 2, "the blocks are called")
    check(texels(texture!) == counting, "shared with the context")
}

#endif

testMath()
testMatrixStack()
#if os(macOS)
let attributes = [NSOpenGLPFAOpenGLProfile, NSOpenGLProfileVersion3_2Core, NSOpenGLPFAColorSize, 24, 0].map { NSOpenGLPixelFormatAttribute($0) }
if let pixelFormat = NSOpenGLPixelFormat(attributes: attributes), let context = NSOpenGLContext(format: pixelFormat, share: nil) {
    NSOpenGLContext.clearCurrentContext()
    check(failure { _ = try GLKTextureLoader.texture(withContentsOf: color) }?.code == 17, "no context")
    context.makeCurrentContext()
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("GLKitTests-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    func file(_ name: String, _ image: CGImage) -> String {
        let url = folder.appendingPathComponent(name + ".png")
        try! png(image).write(to: url)
        return url.path
    }
    try testTextures()
    try testBinding()
    try testOrigin()
    try testMipmaps()
    try testImages()
    try testCubes(file)
    testErrors()
    testWithoutWaiting(context, file("color", picture(2, 2)))
    print("GLKit tests passed")
} else {
    print("GLKit tests passed, without those that need OpenGL")
}
#else
try testOpenGLES()
print("GLKit tests passed")
#endif

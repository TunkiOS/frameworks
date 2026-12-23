import CoreGraphics
import Foundation
import GLKitPrivate
import ImageIO
#if os(macOS)
import AppKit
import OpenGL.GL3
#else
import OpenGLES
import OpenGLES.ES3
import UIKit
#endif

// Textures from pictures, in the current OpenGL context or in one that shares its textures.

/// What a texture is, which its GLKTextureInfo tells.
final class TextureFacts: NSObject {
    var name: GLuint = 0
    var target = GLenum(GL_TEXTURE_2D)
    var width: GLuint = 0
    var height: GLuint = 0
    var alphaState = GLKTextureInfoAlphaState.none
    var levels: GLuint?
}

@objc @implementation extension GLKTextureInfo {
    @nonobjc final let facts: TextureFacts

    @objc(initWithFacts:) fileprivate init(_ facts: TextureFacts) {
        self.facts = facts
        super.init()
    }

    var name: GLuint { facts.name }
    var target: GLenum { facts.target }
    var width: GLuint { facts.width }
    var height: GLuint { facts.height }
    var depth: GLuint { 1 }
    var alphaState: GLKTextureInfoAlphaState { facts.alphaState }
    // QUIRK: this is the top left also when GLKTextureLoaderOriginBottomLeft turned the picture around. Seen through the public
    // methods on macOS 27.0; testOrigin pins it.
    var textureOrigin: GLKTextureInfoOrigin { .topLeft }
    var containsMipmaps: Bool { facts.levels != nil }
    // QUIRK: this is 1 without mipmaps, and with them the number of levels below the largest one. Seen like the origin;
    // testMipmaps pins it.
    var mimapLevelCount: GLuint { facts.levels ?? 1 }
    var arrayLength: GLuint { 1 }

    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }

    public override var description: String {
        "<GLKTextureInfo: \(name), \(width) x \(height)\(target == GLenum(GL_TEXTURE_CUBE_MAP) ? " cube" : "")\(containsMipmaps ? ", mipmaps" : "")>"
    }
}

private func failure(_ code: GLKTextureLoaderError, _ message: String, openGL: GLenum? = nil) -> NSError {
    var information: [String: Any] = [GLKTextureLoaderErrorKey: message, NSLocalizedDescriptionKey: message]
    if let openGL { information[GLKTextureLoaderGLErrorKey] = NSNumber(value: openGL) }
    return NSError(domain: GLKTextureLoaderErrorDomain, code: Int(code.rawValue), userInfo: information)
}

extension TexturePicture {
    /// The pixels of an image, as they are when they have 8 or 16 bits, and drawn otherwise.
    fileprivate init(_ image: CGImage) throws {
        if let layout = PictureLayout(image), let data = image.dataProvider?.data as Data?, let picture = TexturePicture([UInt8](data), layout) {
            self = picture
            return
        }
        let row = image.width * 4
        var bytes = [UInt8](repeating: 0, count: row * image.height)
        let isDrawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let space = CGColorSpace(name: CGColorSpace.sRGB),
                  let context = CGContext(data: buffer.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: row,
                                          space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        guard isDrawn else { throw failure(.dataPreprocessingFailure, "The picture can't be decoded") }
        self.init(width: image.width, height: image.height, channels: 4, bytesPerChannel: 1, hasAlpha: true, isPremultiplied: true, bytes: bytes)
    }

    fileprivate init(data: Data) throws {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw failure(.dataPreprocessingFailure, "The picture can't be decoded")
        }
        try self.init(image)
        dropNothing()
    }

    fileprivate init(url: URL) throws {
        guard let data = try? Data(contentsOf: url) else {
            throw failure(.fileOrURLNotFound, "There is no \(url.lastPathComponent) at the given location")
        }
        try self.init(data: data)
    }

    fileprivate init(name: String, scaleFactor: CGFloat, bundle: Bundle?) throws {
#if !os(macOS)
        guard let pixels = UIImage(named: name, in: bundle ?? .main, compatibleWith: UITraitCollection(displayScale: max(scaleFactor, 1)))?.cgImage else {
            throw failure(.fileOrURLNotFound, "There is no image named \(name) in the bundle")
        }
        try self.init(pixels)
#else
        guard let image = (bundle ?? .main).image(forResource: name) else {
            throw failure(.fileOrURLNotFound, "There is no image named \(name) in the bundle")
        }
        // The representation with the pixels a point has at this scale, or the one that is closest to it.
        let wanted = image.size.width * max(scaleFactor, 1)
        let best = image.representations.min { abs(CGFloat($0.pixelsWide) - wanted) < abs(CGFloat($1.pixelsWide) - wanted) }
        guard let pixels = (best as? NSBitmapImageRep)?.cgImage ?? image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            throw failure(.dataPreprocessingFailure, "The picture can't be decoded")
        }
        try self.init(pixels)
#endif
    }
}

extension PictureLayout {
    /// The layout of an image, or nil for one that isn't gray or red, green and blue with whole numbers.
    fileprivate init?(_ image: CGImage) {
        guard let space = image.colorSpace, !image.bitmapInfo.contains(.floatComponents),
              space.model == .rgb || space.model == .monochrome else { return nil }
        let order: Order
        switch image.byteOrderInfo {
        case .orderDefault, .order16Big, .order32Big: order = .big
        case .order16Little: order = .little16
        case .order32Little: order = .little32
        default: return nil
        }
        let alpha: Alpha
        switch image.alphaInfo {
        case .none: alpha = .none
        case .first, .premultipliedFirst: alpha = .first
        case .last, .premultipliedLast: alpha = .last
        case .noneSkipFirst: alpha = .ignoredFirst
        case .noneSkipLast: alpha = .ignoredLast
        default: return nil
        }
        self.init(width: image.width, height: image.height, bitsPerChannel: image.bitsPerComponent, bitsPerPixel: image.bitsPerPixel,
                  bytesPerRow: image.bytesPerRow, colors: space.model == .rgb ? 3 : 1, alpha: alpha,
                  isPremultiplied: [.premultipliedFirst, .premultipliedLast].contains(image.alphaInfo), order: order)
    }
}

/// Makes a texture of one picture, or a cube of six.
private func makeTexture(_ faces: [TexturePicture], _ options: [String: NSNumber]?) throws -> GLKTextureInfo {
    func isOn(_ option: String) -> Bool { options?[option]?.boolValue ?? false }
#if os(macOS)
    let hasContext = CGLGetCurrentContext() != nil
#else
    let hasContext = EAGLContext.current() != nil
#endif
    guard hasContext else { throw failure(.invalidEAGLContext, "There is no current OpenGL context") }
#if os(macOS)
    var pictures = faces
#else
    // OpenGL ES 2 has channels of 8 bits only.
    var pictures = faces.map(\.withBytes)
#endif
    let first = pictures[0], isCube = pictures.count == 6, multiplies = isOn(GLKTextureLoaderApplyPremultiplication)
#if os(macOS)
    let kept = first.internalFormat(sRGB: isOn(GLKTextureLoaderSRGB)), format = first.format
#else
    let grayscaleAsAlpha = isOn(GLKTextureLoaderGrayscaleAsAlpha)
    let kept = first.embeddedInternalFormat(sRGB: isOn(GLKTextureLoaderSRGB), grayscaleAsAlpha: grayscaleAsAlpha)
    let format = first.embeddedFormat(grayscaleAsAlpha: grayscaleAsAlpha)
#endif
    guard let kept else {
        throw failure(.incompatibleFormatSRGB, "A picture with \(first.channels) channels of \(first.bytesPerChannel * 8) bits can't be sRGB")
    }
    for index in pictures.indices {
        if isOn(GLKTextureLoaderOriginBottomLeft) { pictures[index].flip() }
        if multiplies { pictures[index].premultiply() }
    }

    let facts = TextureFacts()
    facts.target = GLenum(isCube ? GL_TEXTURE_CUBE_MAP : GL_TEXTURE_2D)
    facts.width = GLuint(first.width)
    facts.height = GLuint(first.height)
    // QUIRK: colors that a CGImage already has multiplied stay so, and the state doesn't tell unless the option is given. Seen
    // through the public methods on macOS 27.0; testImages pins it.
    facts.alphaState = !first.hasAlpha ? .none : multiplies ? .premultiplied : .nonPremultiplied

    while glGetError() != GLenum(GL_NO_ERROR) {}
    var alignment: GLint = 4
    glGetIntegerv(GLenum(GL_UNPACK_ALIGNMENT), &alignment)
    glPixelStorei(GLenum(GL_UNPACK_ALIGNMENT), 1)
    defer { glPixelStorei(GLenum(GL_UNPACK_ALIGNMENT), alignment) }
    // QUIRK: the new texture stays bound. Seen like the state; testBinding pins it.
    glGenTextures(1, &facts.name)
    glBindTexture(facts.target, facts.name)
    for (index, picture) in pictures.enumerated() {
        let target = isCube ? GLenum(GL_TEXTURE_CUBE_MAP_POSITIVE_X) + GLenum(index) : facts.target
#if os(macOS)
        glTexImage2D(target, 0, picture.internalFormat(sRGB: isOn(GLKTextureLoaderSRGB)) ?? kept, GLsizei(picture.width), GLsizei(picture.height), 0,
                     picture.format, picture.type, picture.bytes)
#else
        glTexImage2D(target, 0, kept, GLsizei(picture.width), GLsizei(picture.height), 0, format, picture.type, picture.bytes)
#endif
    }
    let hasMipmaps = isOn(GLKTextureLoaderGenerateMipmaps)
    if hasMipmaps { glGenerateMipmap(facts.target) }
    facts.levels = hasMipmaps ? GLuint(first.smallerLevels) : nil
    glTexParameteri(facts.target, GLenum(GL_TEXTURE_MIN_FILTER), hasMipmaps ? GL_LINEAR_MIPMAP_LINEAR : GL_LINEAR)
    glTexParameteri(facts.target, GLenum(GL_TEXTURE_MAG_FILTER), GL_LINEAR)
    glTexParameteri(facts.target, GLenum(GL_TEXTURE_WRAP_S), GL_CLAMP_TO_EDGE)
    glTexParameteri(facts.target, GLenum(GL_TEXTURE_WRAP_T), GL_CLAMP_TO_EDGE)
    let problem = glGetError()
    guard problem == GLenum(GL_NO_ERROR) else {
        glDeleteTextures(1, &facts.name)
        throw failure(.uncompressedTextureUpload, "OpenGL doesn't take the texture", openGL: problem)
    }
    return GLKTextureInfo(facts)
}

private func makeCube(_ picture: TexturePicture, _ options: [String: NSNumber]?) throws -> GLKTextureInfo {
    guard let faces = picture.faces else {
        throw failure(.unsupportedCubeMapDimensions, "The picture isn't six squares in a row or a column")
    }
    return try makeTexture(faces, options)
}

#if os(macOS)
private typealias LoaderContext = NSOpenGLContext
#else
private typealias LoaderContext = EAGLContext
#endif

@objc @implementation extension GLKTextureLoader {
    /// The context that textures are made in when nothing waits for them.
    @nonobjc fileprivate final let ownContext: LoaderContext?
    @nonobjc final let work = DispatchQueue(label: "GLKTextureLoader")

    override init() {
        ownContext = nil
        super.init()
    }

#if os(macOS)
    @objc(initWithShareContext:) init(share context: NSOpenGLContext) {
        ownContext = NSOpenGLContext(format: context.pixelFormat, share: context)
        super.init()
    }
#else
    @objc(initWithSharegroup:) init(sharegroup: EAGLSharegroup) {
        ownContext = EAGLContext(api: .openGLES2, sharegroup: sharegroup)
        super.init()
    }
#endif

    // MARK: Into the current context

    @objc(textureWithContentsOfFile:options:error:)
    class func texture(withContentsOfFile path: String, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeTexture([TexturePicture(url: URL(fileURLWithPath: path))], options)
    }

    @objc(textureWithContentsOfURL:options:error:)
    class func texture(withContentsOf url: URL, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeTexture([TexturePicture(url: url)], options)
    }

    @objc(textureWithName:scaleFactor:bundle:options:error:)
    class func texture(withName name: String, scaleFactor: CGFloat, bundle: Bundle?, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeTexture([TexturePicture(name: name, scaleFactor: scaleFactor, bundle: bundle)], options)
    }

    @objc(textureWithContentsOfData:options:error:)
    class func texture(withContentsOf data: Data, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeTexture([TexturePicture(data: data)], options)
    }

    @objc(textureWithCGImage:options:error:)
    class func texture(with cgImage: CGImage, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeTexture([TexturePicture(cgImage)], options)
    }

    @objc(cubeMapWithContentsOfFiles:options:error:)
    class func cubeMap(withContentsOfFiles paths: [Any], options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        guard paths.count == 6 else { throw failure(.cubeMapInvalidNumFiles, "A cube has 6 files, and not \(paths.count)") }
        let faces = try paths.map { path in
            guard let url = path as? URL ?? (path as? String).map({ URL(fileURLWithPath: $0) }) else {
                throw failure(.fileOrURLNotFound, "\(path) is no path or URL")
            }
            return try TexturePicture(url: url)
        }
        let side = faces[0].width
        guard faces.allSatisfy({ $0.width == side && $0.height == side }) else {
            throw failure(.uncompressedTextureUpload, "The faces of the cube aren't squares of one size", openGL: GLenum(GL_INVALID_VALUE))
        }
        return try makeTexture(faces, options)
    }

    @objc(cubeMapWithContentsOfFile:options:error:)
    class func cubeMap(withContentsOfFile path: String, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeCube(TexturePicture(url: URL(fileURLWithPath: path)), options)
    }

    @objc(cubeMapWithContentsOfURL:options:error:)
    class func cubeMap(withContentsOf url: URL, options: [String: NSNumber]? = nil) throws -> GLKTextureInfo {
        try makeCube(TexturePicture(url: url), options)
    }

    // MARK: Without waiting

    /// Makes a texture on another thread, and gives it to the block on a queue, which is the main one without any.
    @nonobjc final func load(_ queue: DispatchQueue?, _ block: @escaping GLKTextureLoaderCallback, _ make: @escaping () throws -> GLKTextureInfo) {
        work.async { [self] in
            let result = Result {
                guard let ownContext else { throw failure(.invalidEAGLContext, "The loader has no OpenGL context") }
#if os(macOS)
                ownContext.makeCurrentContext()
                defer { NSOpenGLContext.clearCurrentContext() }
#else
                EAGLContext.setCurrent(ownContext)
                defer { EAGLContext.setCurrent(nil) }
#endif
                let texture = try make()
                // Other contexts see a texture once the commands that fill it are done.
                glFinish()
                return texture
            }
            (queue ?? .main).async {
                switch result {
                case .success(let texture): block(texture, nil)
                case .failure(let error): block(nil, error)
                }
            }
        }
    }

    @objc(textureWithContentsOfFile:options:queue:completionHandler:)
    func texture(withContentsOfFile path: String, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.texture(withContentsOfFile: path, options: options) }
    }

    @objc(textureWithContentsOfURL:options:queue:completionHandler:)
    func texture(withContentsOf url: URL, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.texture(withContentsOf: url, options: options) }
    }

    @objc(textureWithName:scaleFactor:bundle:options:queue:completionHandler:)
    func texture(withName name: String, scaleFactor: CGFloat, bundle: Bundle?, options: [String: NSNumber]?, queue: DispatchQueue?,
                 completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.texture(withName: name, scaleFactor: scaleFactor, bundle: bundle, options: options) }
    }

    @objc(textureWithContentsOfData:options:queue:completionHandler:)
    func texture(withContentsOf data: Data, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.texture(withContentsOf: data, options: options) }
    }

    @objc(textureWithCGImage:options:queue:completionHandler:)
    func texture(with cgImage: CGImage, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.texture(with: cgImage, options: options) }
    }

    @objc(cubeMapWithContentsOfFiles:options:queue:completionHandler:)
    func cubeMap(withContentsOfFiles paths: [Any], options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.cubeMap(withContentsOfFiles: paths, options: options) }
    }

    @objc(cubeMapWithContentsOfFile:options:queue:completionHandler:)
    func cubeMap(withContentsOfFile path: String, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.cubeMap(withContentsOfFile: path, options: options) }
    }

    @objc(cubeMapWithContentsOfURL:options:queue:completionHandler:)
    func cubeMap(withContentsOf url: URL, options: [String: NSNumber]?, queue: DispatchQueue?, completionHandler block: @escaping GLKTextureLoaderCallback) {
        load(queue, block) { try GLKTextureLoader.cubeMap(withContentsOf: url, options: options) }
    }
}

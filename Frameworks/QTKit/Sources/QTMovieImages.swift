import AppKit
import CoreImage
import CoreVideo
import QTKitPrivate

@objc(QTMovie_Image) @implementation
extension QTMovie {
    /// The picture at the poster time, of the tracks used in the poster.
    func posterImage() -> NSImage? { (try? model.picture(at: model.posterTime, usage: .poster)).flatMap { $0.image() } }

    /// The picture showing now.
    func currentFrameImage() -> NSImage? { (try? model.currentPicture()).flatMap { $0.image() } }

    @objc(frameImageAtTime:)
    func frameImage(at time: QTTime) -> NSImage? { (try? model.picture(at: time.movieTime)).flatMap { $0.image() } }

    /// The picture at a time, as the kind of object the attributes ask for, autoreleased.
    ///
    /// The size is the movie's current one unless they give another. The pixel format of a
    /// buffer is 32 bits, blue first, and pictures are always made at the best quality, from
    /// whole frames.
    @objc(frameImageAtTime:withAttributes:error:)
    func frameImage(at time: QTTime, withAttributes attributes: [AnyHashable: Any]?, error errorPtr: NSErrorPointer) -> UnsafeMutableRawPointer? {
        do {
            return Unmanaged.passRetained(try frame(at: time, attributes)).autorelease().toOpaque()
        } catch {
            errorPtr?.pointee = error as NSError
            return nil
        }
    }
}

extension QTMovie {
    @nonobjc fileprivate final func frame(at time: QTTime, _ attributes: [AnyHashable: Any]?) throws -> AnyObject {
        let size = (attributes?[QTMovieFrameImageSize] as? NSValue).map { MovieSize($0.sizeValue) } ?? model.currentSize
        let picture = try reporting { try model.picture(at: time.movieTime, size: size) }
        let object: AnyObject?
        switch attributes?[QTMovieFrameImageType] as? String ?? QTMovieFrameImageTypeNSImage {
        case QTMovieFrameImageTypeNSImage: object = picture.image(attributes?[QTMovieFrameImageRepresentationsType] as? [Any])
        case QTMovieFrameImageTypeCGImageRef: object = picture.cgImage
        case QTMovieFrameImageTypeCIImage: object = picture.cgImage.map(CIImage.init)
        case QTMovieFrameImageTypeCVPixelBufferRef: object = picture.pixelBuffer
        case QTMovieFrameImageTypeCVOpenGLTextureRef:
            object = picture.texture(attributes?[QTMovieFrameImageOpenGLContext] as? NSValue, attributes?[QTMovieFrameImagePixelFormat] as? NSValue)
        default: object = nil
        }
        guard let object else { throw MovieError.noPicture.error }
        return object
    }
}

extension MoviePicture {
    var cgImage: CGImage? {
        let data = withUnsafeBytes { Data($0) }
        guard let provider = CGDataProvider(data: data as CFData), let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        // Pixels are opaque or have nothing in them, which is the same multiplied or not.
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: bytesPerRow, space: space,
                       bitmapInfo: info, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    /// An image with a bitmap, or with the representations of the classes named.
    func image(_ representations: [Any]? = nil) -> NSImage? {
        guard let picture = cgImage else { return nil }
        let image = NSImage(size: NSSize(width: width, height: height))
        for type in representations ?? [NSBitmapImageRep.self] {
            let name = type as? String ?? (type as? AnyClass).map(NSStringFromClass)
            image.addRepresentation(name == "NSCIImageRep" ? NSCIImageRep(ciImage: CIImage(cgImage: picture)) : NSBitmapImageRep(cgImage: picture))
        }
        return image
    }

    /// A buffer that Core Video, Core Image and the graphics hardware can use.
    var pixelBuffer: CVPixelBuffer? {
        let attributes = [
            kCVPixelBufferIOSurfacePropertiesKey: [:], kCVPixelBufferCGImageCompatibilityKey: true, kCVPixelBufferCGBitmapContextCompatibilityKey: true,
        ] as CFDictionary
        var made: CVPixelBuffer?
        guard CVPixelBufferCreate(nil, width, height, kCVPixelFormatType_32BGRA, attributes, &made) == kCVReturnSuccess, let buffer = made,
              CVPixelBufferLockBaseAddress(buffer, []) == kCVReturnSuccess else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let rowBytes = CVPixelBufferGetBytesPerRow(buffer)
        withUnsafeBytes { bytes in
            for row in 0..<height { (base + row * rowBytes).copyMemory(from: bytes.baseAddress! + row * bytesPerRow, byteCount: width * 4) }
        }
        return buffer
    }

    /// A texture in an OpenGL context, given with its pixel format as pointers in values.
    func texture(_ context: NSValue?, _ format: NSValue?) -> AnyObject? {
        guard let context = context?.pointerValue, let format = format?.pointerValue, let buffer = pixelBuffer else { return nil }
        var cache: CVOpenGLTextureCache?
        guard CVOpenGLTextureCacheCreate(nil, nil, context.assumingMemoryBound(to: _CGLContextObject.self), CGLPixelFormatObj(format), nil, &cache) == kCVReturnSuccess, let cache else { return nil }
        var texture: CVOpenGLTexture?
        CVOpenGLTextureCacheCreateTextureFromImage(nil, cache, buffer, nil, &texture)
        return texture
    }
}

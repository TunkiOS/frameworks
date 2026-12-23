import CoreGraphics
import CoreImagePrivate
import Foundation

/// An image's recipe, for the Objective-C classes.
@objc(CIFXNode) final class CIFXNode: NSObject {
    let node: ImageNode

    init(_ node: ImageNode) { self.node = node }

    // MARK: Making

    @objc class func empty() -> CIFXNode { CIFXNode(.empty) }

    @objc(colorRed:green:blue:alpha:) class func color(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> CIFXNode {
        CIFXNode(.color(PixelColor(Float(red), Float(green), Float(blue), Float(alpha))))
    }

    /// A block of memory in a format; nil if the format isn't known or the memory is too little. Without a color space the
    /// numbers are taken as they are.
    @objc(bitmap:length:rowBytes:width:height:format:colorSpace:)
    class func bitmap(_ bytes: UnsafeRawPointer, length: Int, rowBytes: Int, width: Int, height: Int, format: Int32, colorSpace: CGColorSpace?) -> CIFXNode? {
        guard var pixels = Bitmaps.pixels(UnsafeRawBufferPointer(start: bytes, count: length), rowBytes: rowBytes, width: width, height: height, format: format)
        else { return nil }
        guard let colorSpace else { return CIFXNode(.pixels(pixels)) }
        pixels = ColorSpaces.convert(pixels, from: colorSpace, to: nil)
        return CIFXNode(.pixels(pixels, managed: true))
    }

    /// An image of Core Graphics, decoded when it is first rendered. An image that isn't managed keeps its numbers.
    @objc(image:colorSpace:managed:) class func image(_ image: CGImage, colorSpace: CGColorSpace?, managed: Bool) -> CIFXNode {
        let rect = PixelRect(x: 0, y: 0, width: image.width, height: image.height)
        return CIFXNode(.pixels(in: rect, managed: managed) {
            var source = image
            if let colorSpace, let copy = image.copy(colorSpace: colorSpace) { source = copy }
            let own = source.colorSpace.flatMap { $0.model == .rgb ? $0 : nil }
            return ColorSpaces.draw(source, in: managed ? nil : own, rect) ?? PixelBuffer(rect)
        })
    }

    /// An image whose pixels `render` writes, as premultiplied float RGBA of the working space: the bytes, the number of bytes a
    /// row, the column and row of the lower left corner, the width, the height, and whether the space is linear.
    @objc(extent:rendering:)
    class func made(extent: CGRect, _ render: @escaping (UnsafeMutableRawPointer, Int, Int, Int, Int, Int, Bool) -> Void) -> CIFXNode {
        CIFXNode(ImageNode(extent: extent) { rect, space in
            var out = PixelBuffer(rect)
            out.data.withUnsafeMutableBytes { render($0.baseAddress!, rect.width * 16, rect.x, rect.y, rect.width, rect.height, space == .linear) }
            return out
        })
    }

    // MARK: Changing

    @objc var extent: CGRect { node.extent }

    @objc(transformed:) func transformed(_ transform: CGAffineTransform) -> CIFXNode { CIFXNode(node.transformed(transform)) }
    @objc(cropped:) func cropped(_ rect: CGRect) -> CIFXNode { CIFXNode(node.cropped(to: rect)) }
    @objc func clamped() -> CIFXNode { CIFXNode(node.clamped()) }
    @objc(sampledNearest:) func sampled(nearest: Bool) -> CIFXNode { CIFXNode(node.sampling(nearest: nearest)) }
    @objc(opaqueIn:) func opaque(in rect: CGRect) -> CIFXNode { CIFXNode(node.settingAlphaOne(in: rect)) }
    @objc(blurred:) func blurred(_ sigma: Double) -> CIFXNode { CIFXNode(node.blurred(sigma: sigma)) }
    @objc func premultiplied() -> CIFXNode { CIFXNode(node.mappedRaw { PixelColor($0.x * $0.w, $0.y * $0.w, $0.z * $0.w, $0.w) }) }

    @objc func unpremultiplied() -> CIFXNode {
        CIFXNode(node.mappedRaw { $0.w == 0 ? $0 : PixelColor($0.x / $0.w, $0.y / $0.w, $0.z / $0.w, $0.w) })
    }

    /// The numbers taken as sRGB (or, encoding, given as sRGB). There is nothing to do where the working space isn't managed.
    @objc(curved:) func curved(encoding: Bool) -> CIFXNode {
        CIFXNode(node.mapped { space in
            guard space == .linear else { return { $0 } }
            let curve = encoding ? WorkingSpace.encoded : WorkingSpace.decoded
            return { PixelColor(curve($0.x), curve($0.y), curve($0.z), $0.w) }
        })
    }

    @objc func lab() -> CIFXNode { CIFXNode(node.mapped { LabColor.lab($0) }) }
    @objc func unlab() -> CIFXNode { CIFXNode(node.mapped { LabColor.linear($0) }) }

    /// The image blended onto another by a built-in kernel.
    @objc(blended:onto:) func blended(_ kernel: String, onto backdrop: CIFXNode) -> CIFXNode? {
        ImageCompositing.kernel(named: kernel, source: node, backdrop: backdrop.node).map(CIFXNode.init)
    }

    @objc(kernelName:) class func kernelName(_ kernel: String) -> String { ImageCompositing.kernelName(kernel) }

    /// The transform for an EXIF orientation of an image of this size.
    @objc(orientation:size:) class func orientation(_ orientation: Int32, size: CGSize) -> CGAffineTransform {
        ImageNode.orientationTransform(orientation, size: size)
    }

    // MARK: Rendering

    /// Writes a rectangle to memory; false for a format that isn't known. Without a color space the working space's numbers are
    /// written as they are. The alpha mode is that of a render destination: 0 for
    /// an alpha of 1, 1 for colors multiplied by their alpha, 2 for others.
    @objc(render:rowBytes:x:y:width:height:format:colorSpace:linear:alphaMode:)
    func render(_ bytes: UnsafeMutableRawPointer, rowBytes: Int, x: Int, y: Int, width: Int, height: Int, format: Int32, colorSpace: CGColorSpace?,
                linear: Bool, alphaMode: UInt) -> Bool {
        guard let layout = BitmapFormat.format(code: format) else { return false }
        let rect = PixelRect(x: x, y: y, width: width, height: height)
        guard !rect.isEmpty else { return true }
        let space: WorkingSpace = linear ? .linear : .unmanaged
        let limited = layout.component == .byte || layout.component == .short
        var pixels = Bitmaps.rendered(node, rect, in: space, managed: colorSpace != nil, clamped: false)
        if let colorSpace { pixels = ColorSpaces.convert(pixels, from: nil, to: colorSpace) }
        if limited { Bitmaps.clamp(&pixels) }
        for i in pixels.data.indices where alphaMode != 1 {
            let c = pixels.data[i]
            if alphaMode == 0 { pixels.data[i].w = 1 } else if c.w > 0 { pixels.data[i] = PixelColor(c.x / c.w, c.y / c.w, c.z / c.w, c.w) }
        }
        layout.write(pixels, to: bytes, rowBytes: rowBytes)
        return true
    }

    @objc(bytesPerPixel:) class func bytesPerPixel(_ format: Int32) -> Int { BitmapFormat.format(code: format)?.pixelBytes ?? 0 }
}

/// Core Graphics' conversions between color spaces. Where a space is nil, sRGB is meant.
enum ColorSpaces {
    static let standard = CGColorSpace(name: CGColorSpace.extendedSRGB)!

    /// Whether the numbers of a space are those of sRGB. The spaces of devices count as such.
    static func isStandard(_ space: CGColorSpace) -> Bool {
        if space.model == .monochrome { return !isLinear(space) }
        guard space.model == .rgb else { return false }
        guard let name = space.name as String? else { return false }
        return [CGColorSpace.sRGB, CGColorSpace.extendedSRGB, "kCGColorSpaceDeviceRGB" as CFString].contains { $0 as String == name }
    }

    private static func isLinear(_ space: CGColorSpace) -> Bool { (space.name as String?)?.contains("Linear") == true }

    private static func context(_ rect: PixelRect, _ space: CGColorSpace, _ data: UnsafeMutableRawPointer?) -> CGContext? {
        CGContext(data: data, width: rect.width, height: rect.height, bitsPerComponent: 32, bytesPerRow: rect.width * 16, space: space,
                  bitmapInfo: CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)
    }

    /// The pixels of an image, premultiplied, as numbers of a space.
    static func draw(_ image: CGImage, in space: CGColorSpace?, _ rect: PixelRect) -> PixelBuffer? {
        var out = PixelBuffer(rect)
        let drawn = out.data.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = context(rect, space ?? standard, bytes.baseAddress) ?? context(rect, standard, bytes.baseAddress) else { return false }
            context.setBlendMode(.copy)
            context.interpolationQuality = .none
            context.draw(image, in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height))
            return true
        }
        return drawn ? out : nil
    }

    /// The same colors as numbers of another space.
    static func convert(_ pixels: PixelBuffer, from source: CGColorSpace?, to target: CGColorSpace?) -> PixelBuffer {
        if (source.map(isStandard) ?? true) && (target.map(isStandard) ?? true) { return pixels }
        // Gray is taken as light or as sRGB; it has no primaries to convert.
        for (space, curve) in [(source, WorkingSpace.encoded), (target, WorkingSpace.decoded)] {
            if let space, space.model == .monochrome {
                var out = pixels
                for i in out.data.indices where out.data[i].w != 0 {
                    let c = out.data[i]
                    out.data[i] = PixelColor(curve(c.x / c.w) * c.w, curve(c.y / c.w) * c.w, curve(c.z / c.w) * c.w, c.w)
                }
                return out
            }
        }
        var copy = pixels
        let space = source ?? standard
        let image = copy.data.withUnsafeMutableBytes { context(pixels.rect, space, $0.baseAddress)?.makeImage() }
        guard var out = image.flatMap({ draw($0, in: target, pixels.rect) }) else { return pixels }
        // Core Graphics may round where nothing is to be changed.
        for i in out.data.indices { out.data[i].w = pixels.data[i].w }
        return out
    }
}
